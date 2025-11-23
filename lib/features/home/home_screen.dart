import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_providers.dart';
import '../../data/local_storage/pairing_storage.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/decision.dart';
import '../../data/models/milestone.dart';
import '../../widgets/shared/animated_list_item.dart';
import '../../widgets/shared/combined_decision_card.dart';
import '../../widgets/shared/partner_decision_card.dart';
import '../../core/utils/page_transitions.dart';
import '../questionnaire/questionnaire_screen.dart';
import '../topics/topics_screen.dart';
import '../timeline/timeline_screen.dart';
import '../decision/decision_screen.dart';
import '../help/help_screen.dart';
import '../settings/settings_screen.dart';
import '../questionnaire/add_question_screen.dart';
import '../topics/add_topic_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _currentUserId;
  String? _partnerId;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final userId = await PairingStorage.getCurrentUserId();
    final pairingInfo = await PairingStorage.getPairingInfo();
    
    setState(() {
      _currentUserId = userId;
      if (pairingInfo != null) {
        _partnerId = pairingInfo.getPartnerId(userId ?? '');
      }
    });
  }

  Future<void> _switchPerson() async {
    final pairingInfo = await PairingStorage.getPairingInfo();
    if (pairingInfo == null || !pairingInfo.isPaired()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada pairing yang aktif')),
      );
      return;
    }

    final newUserId = _currentUserId == AppConstants.person1Id
        ? AppConstants.person2Id
        : AppConstants.person1Id;

    await PairingStorage.saveCurrentUserId(newUserId);
    await _loadUserInfo();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Berhasil ganti ke $newUserId'),
          duration: const Duration(seconds: 1),
        ),
      );
      // Refresh screen
      setState(() {});
    }
  }

  void _showSwitchPersonDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ganti Person (Testing)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current User: ${_currentUserId ?? "Tidak ada"}'),
            const SizedBox(height: 16),
            const Text('Pilih person untuk testing:'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await PairingStorage.saveCurrentUserId(AppConstants.person1Id);
              await _loadUserInfo();
              if (mounted) {
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Berhasil ganti ke Person 1')),
                );
              }
            },
            child: const Text('Person 1'),
          ),
          TextButton(
            onPressed: () async {
              await PairingStorage.saveCurrentUserId(AppConstants.person2Id);
              await _loadUserInfo();
              if (mounted) {
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Berhasil ganti ke Person 2')),
                );
              }
            },
            child: const Text('Person 2'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final questionRepository = ref.watch(questionRepositoryProvider);
    final topicRepository = ref.watch(topicRepositoryProvider);
    final milestoneRepository = ref.watch(milestoneRepositoryProvider);
    final decisionRepository = ref.watch(decisionRepositoryProvider);

    final questions = questionRepository.getAllQuestions();
    final topics = topicRepository.getAllTopics();
    final milestones = milestoneRepository.getAllMilestones();
    
    // Calculate stats
    final totalQuestions = questions.length;
    final answeredQuestions = _currentUserId != null
        ? questions.where((q) => q.hasAnswerFrom(_currentUserId!)).length
        : 0;
    final totalTopics = topics.length;
    final discussedTopics = topics.where((t) => t.isDiscussed).length;
    final totalMilestones = milestones.length;
    final recentMilestones = milestones.take(3).toList();
    
    // Get decisions
    Decision? decision;
    Decision? partnerDecision;
    if (_currentUserId != null) {
      decision = decisionRepository.getDecisionByUser(_currentUserId!);
    }
    if (_partnerId != null) {
      partnerDecision = decisionRepository.getDecisionByUser(_partnerId!);
    }

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: _showSwitchPersonDialog,
          child: const Text('Taaruf Mandiri'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            tooltip: 'Ganti Person (Testing)',
            onPressed: _switchPerson,
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: 'Cara Pakai Aplikasi',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HelpScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Pengaturan',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              _WelcomeSection(
                currentUserId: _currentUserId,
                partnerId: _partnerId,
              ),
              const SizedBox(height: 16),
              
              // Progress Overview
              _ProgressOverviewCard(
                answeredQuestions: answeredQuestions,
                totalQuestions: totalQuestions,
                discussedTopics: discussedTopics,
                totalTopics: totalTopics,
              ),
              const SizedBox(height: 12),
              
              // Quick Stats
              _QuickStatsGrid(
                totalQuestions: totalQuestions,
                answeredQuestions: answeredQuestions,
                totalTopics: totalTopics,
                discussedTopics: discussedTopics,
                totalMilestones: totalMilestones,
              ),
              const SizedBox(height: 16),
              
              // Recent Activity
              if (recentMilestones.isNotEmpty) ...[
                Text(
                  'Aktivitas Terkini',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                _RecentActivityList(milestones: recentMilestones),
                const SizedBox(height: 16),
              ],
              
              // Combined Decision Status
              if (decision != null || partnerDecision != null) ...[
                CombinedDecisionCard(
                  myDecision: decision,
                  partnerDecision: partnerDecision,
                ),
                const SizedBox(height: 16),
              ],
              
              // Decision Status
              if (decision != null) ...[
                _DecisionStatusCard(
                  decision: decision,
                  partnerDecision: partnerDecision,
                ),
                const SizedBox(height: 16),
              ],
              
              // Partner Decision Status
              if (partnerDecision != null) ...[
                PartnerDecisionCard(
                  partnerDecision: partnerDecision,
                  myDecision: decision,
                ),
                const SizedBox(height: 16),
              ],
              
              // Quick Actions
              Text(
                'Aksi Cepat',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              _QuickActionsGrid(
                onAddQuestion: () {
                  Navigator.push(
                    context,
                    ScalePageRoute(
                      page: const AddQuestionScreen(),
                    ),
                  ).then((_) => setState(() {}));
                },
                onAddTopic: () {
                  Navigator.push(
                    context,
                    ScalePageRoute(
                      page: const AddTopicScreen(),
                    ),
                  ).then((_) => setState(() {}));
                },
                onViewQuestions: () {
                  Navigator.push(
                    context,
                    SlidePageRoute(
                      page: const QuestionnaireScreen(),
                    ),
                  );
                },
                onViewTopics: () {
                  Navigator.push(
                    context,
                    SlidePageRoute(
                      page: const TopicsScreen(),
                    ),
                  );
                },
                onViewTimeline: () {
                  Navigator.push(
                    context,
                    SlidePageRoute(
                      page: const TimelineScreen(),
                    ),
                  );
                },
                onViewDecision: () {
                  Navigator.push(
                    context,
                    SlidePageRoute(
                      page: const DecisionScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeSection extends StatelessWidget {
  final String? currentUserId;
  final String? partnerId;

  const _WelcomeSection({
    required this.currentUserId,
    required this.partnerId,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).primaryColor,
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.favorite,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selamat datang!',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        partnerId != null
                            ? 'Anda sudah terhubung dengan partner'
                            : 'Mulai proses taaruf Anda',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressOverviewCard extends StatelessWidget {
  final int answeredQuestions;
  final int totalQuestions;
  final int discussedTopics;
  final int totalTopics;

  const _ProgressOverviewCard({
    required this.answeredQuestions,
    required this.totalQuestions,
    required this.discussedTopics,
    required this.totalTopics,
  });

  @override
  Widget build(BuildContext context) {
    final questionProgress = totalQuestions > 0
        ? answeredQuestions / totalQuestions
        : 0.0;
    final topicProgress = totalTopics > 0
        ? discussedTopics / totalTopics
        : 0.0;
    final overallProgress = (questionProgress + topicProgress) / 2;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Progress Taaruf',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${(overallProgress * 100).toInt()}%',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: overallProgress,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ProgressItem(
                    label: 'Pertanyaan',
                    current: answeredQuestions,
                    total: totalQuestions,
                    icon: Icons.quiz,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _ProgressItem(
                    label: 'Topik',
                    current: discussedTopics,
                    total: totalTopics,
                    icon: Icons.topic,
                    color: AppTheme.secondaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressItem extends StatelessWidget {
  final String label;
  final int current;
  final int total;
  final IconData icon;
  final Color color;

  const _ProgressItem({
    required this.label,
    required this.current,
    required this.total,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '$current / $total',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _QuickStatsGrid extends StatelessWidget {
  final int totalQuestions;
  final int answeredQuestions;
  final int totalTopics;
  final int discussedTopics;
  final int totalMilestones;

  const _QuickStatsGrid({
    required this.totalQuestions,
    required this.answeredQuestions,
    required this.totalTopics,
    required this.discussedTopics,
    required this.totalMilestones,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 3,
      mainAxisSpacing: 3,
      childAspectRatio: 1.2,
      children: [
        _StatCard(
          icon: Icons.quiz,
          label: 'Pertanyaan',
          value: totalQuestions.toString(),
          color: Theme.of(context).primaryColor,
        ),
        _StatCard(
          icon: Icons.check_circle,
          label: 'Terjawab',
          value: answeredQuestions.toString(),
          color: Colors.green,
        ),
        _StatCard(
          icon: Icons.topic,
          label: 'Topik',
          value: totalTopics.toString(),
          color: AppTheme.secondaryColor,
        ),
        _StatCard(
          icon: Icons.timeline,
          label: 'Milestone',
          value: totalMilestones.toString(),
          color: Theme.of(context).primaryColorDark,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentActivityList extends StatelessWidget {
  final List<Milestone> milestones;

  const _RecentActivityList({required this.milestones});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: milestones.asMap().entries.map((entry) {
        final index = entry.key;
        final milestone = entry.value;
        return AnimatedListItem(
          index: index,
          child: Card(
            margin: const EdgeInsets.only(bottom: 4),
            child: ListTile(
            leading: CircleAvatar(
              backgroundColor: milestone.isAuto
                  ? Theme.of(context).primaryColor.withOpacity(0.1)
                  : AppTheme.secondaryColor.withOpacity(0.1),
              child: Icon(
                milestone.isAuto ? Icons.auto_awesome : Icons.star,
                color: milestone.isAuto
                    ? Theme.of(context).primaryColor
                    : AppTheme.secondaryColor,
                size: 20,
              ),
            ),
            title: Text(milestone.title),
            subtitle: Text(
              DateFormatter.formatDate(milestone.date),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  SlidePageRoute(
                    page: const TimelineScreen(),
                  ),
                );
              },
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _DecisionStatusCard extends StatelessWidget {
  final Decision decision;
  final Decision? partnerDecision;

  const _DecisionStatusCard({
    required this.decision,
    this.partnerDecision,
  });

  String _getStatusLabel(String status) {
    switch (status) {
      case AppConstants.decisionInProgress:
        return 'Dalam Proses';
      case AppConstants.decisionContinue:
        return 'Lanjut';
      case AppConstants.decisionStop:
        return 'Berhenti';
      default:
        return 'Tidak Diketahui';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.decisionInProgress:
        return Colors.orange;
      case AppConstants.decisionContinue:
        return Colors.green;
      case AppConstants.decisionStop:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(decision.status);
    final hasPartnerDecision = partnerDecision != null;
    
    return Card(
      color: statusColor.withOpacity(0.1),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            SlidePageRoute(
              page: const DecisionScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: statusColor,
                size: 26,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Status Keputusan Saya',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (hasPartnerDecision) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.people,
                                  size: 12,
                                  color: Colors.blue[700],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Partner juga',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blue[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getStatusLabel(decision.status),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  final VoidCallback onAddQuestion;
  final VoidCallback onAddTopic;
  final VoidCallback onViewQuestions;
  final VoidCallback onViewTopics;
  final VoidCallback onViewTimeline;
  final VoidCallback onViewDecision;

  const _QuickActionsGrid({
    required this.onAddQuestion,
    required this.onAddTopic,
    required this.onViewQuestions,
    required this.onViewTopics,
    required this.onViewTimeline,
    required this.onViewDecision,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 3,
      mainAxisSpacing: 3,
      childAspectRatio: 1.3,
      children: [
        _QuickActionCard(
          icon: Icons.add_circle,
          label: 'Tambah Pertanyaan',
          color: Theme.of(context).primaryColor,
          onTap: onAddQuestion,
        ),
        _QuickActionCard(
          icon: Icons.add_circle_outline,
          label: 'Tambah Topik',
          color: AppTheme.secondaryColor,
          onTap: onAddTopic,
        ),
        _QuickActionCard(
          icon: Icons.quiz,
          label: 'Lihat Pertanyaan',
          color: Theme.of(context).primaryColorDark,
          onTap: onViewQuestions,
        ),
        _QuickActionCard(
          icon: Icons.topic,
          label: 'Lihat Topik',
          color: AppTheme.secondaryDark,
          onTap: onViewTopics,
        ),
        _QuickActionCard(
          icon: Icons.timeline,
          label: 'Timeline',
          color: Colors.purple,
          onTap: onViewTimeline,
        ),
        _QuickActionCard(
          icon: Icons.check_circle,
          label: 'Keputusan',
          color: Colors.teal,
          onTap: onViewDecision,
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
