import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/app_providers.dart';
import '../../data/local_storage/pairing_storage.dart';
import '../../data/models/question.dart';
import '../../widgets/shared/question_card.dart';
import '../../widgets/shared/loading_skeleton.dart';
import '../../widgets/shared/empty_state.dart';
import '../../widgets/shared/animated_list_item.dart';
import '../../core/utils/page_transitions.dart';
import 'question_detail_screen.dart';
import 'add_question_screen.dart';

enum QuestionFilter { all, answered, unanswered, myQuestions, partnerQuestions }
enum QuestionSort { newest, oldest, alphabetical }

class QuestionnaireScreen extends ConsumerStatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  ConsumerState<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends ConsumerState<QuestionnaireScreen> {
  String? _currentUserId;
  String? _partnerId;
  final TextEditingController _searchController = TextEditingController();
  QuestionFilter _selectedFilter = QuestionFilter.all;
  QuestionSort _selectedSort = QuestionSort.newest;
  bool _showFilters = false;
  bool _showStats = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  bool get _hasActiveFilters {
    return _selectedFilter != QuestionFilter.all || 
           _selectedSort != QuestionSort.newest;
  }

  void _clearFilters() {
    setState(() {
      _selectedFilter = QuestionFilter.all;
      _selectedSort = QuestionSort.newest;
      _searchController.clear();
    });
  }

  Map<String, int> _getStatistics(List<Question> allQuestions) {
    if (_currentUserId == null) {
      return {'total': 0, 'answered': 0, 'fromPartner': 0};
    }
    
    return {
      'total': allQuestions.length,
      'answered': allQuestions.where((q) => q.hasAnswerFrom(_currentUserId!)).length,
      'fromPartner': allQuestions.where((q) => q.createdBy == _partnerId).length,
    };
  }

  List<Question> _filterAndSortQuestions(List<Question> questions) {
    var filtered = questions;

    // Search filter
    if (_searchController.text.isNotEmpty) {
      final searchLower = _searchController.text.toLowerCase();
      filtered = filtered.where((q) {
        return q.questionText.toLowerCase().contains(searchLower) ||
            (q.category?.toLowerCase().contains(searchLower) ?? false);
      }).toList();
    }

    // Status filter
    if (_currentUserId != null) {
      switch (_selectedFilter) {
        case QuestionFilter.answered:
          filtered = filtered.where((q) => q.hasAnswerFrom(_currentUserId!)).toList();
          break;
        case QuestionFilter.unanswered:
          filtered = filtered.where((q) => !q.hasAnswerFrom(_currentUserId!)).toList();
          break;
        case QuestionFilter.myQuestions:
          filtered = filtered.where((q) => q.createdBy == _currentUserId).toList();
          break;
        case QuestionFilter.partnerQuestions:
          filtered = filtered.where((q) => q.createdBy == _partnerId).toList();
          break;
        case QuestionFilter.all:
          break;
      }
    }

    // Sort
    switch (_selectedSort) {
      case QuestionSort.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case QuestionSort.oldest:
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case QuestionSort.alphabetical:
        filtered.sort((a, b) => a.questionText.compareTo(b.questionText));
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final questionRepository = ref.watch(questionRepositoryProvider);
    final allQuestions = questionRepository.getAllQuestions();
    final questions = _filterAndSortQuestions(allQuestions);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pertanyaan'),
        actions: [
          if (_hasActiveFilters)
            IconButton(
              icon: const Icon(Icons.clear_all),
              onPressed: _clearFilters,
              tooltip: 'Hapus Semua Filter',
            ),
          Stack(
            children: [
              IconButton(
                icon: Icon(_showFilters ? Icons.filter_list : Icons.filter_list_off),
                onPressed: () {
                  setState(() {
                    _showFilters = !_showFilters;
                  });
                },
                tooltip: _showFilters ? 'Sembunyikan Filter' : 'Tampilkan Filter',
              ),
              if (_hasActiveFilters)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 8,
                      minHeight: 8,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _currentUserId == null
          ? const ContextualLoadingWidget(message: 'Memuat data...')
          : allQuestions.isEmpty
              ? EmptyStateWidget(
                  title: 'Belum ada pertanyaan',
                  message: 'Tambahkan pertanyaan untuk saling mengenal lebih dalam dengan partner Anda',
                  icon: Icons.quiz_outlined,
                  actionLabel: 'Tambah Pertanyaan',
                  onAction: () {
                    Navigator.push(
                      context,
                      SlidePageRoute(
                        page: const AddQuestionScreen(),
                      ),
                    ).then((_) => setState(() {}));
                  },
                )
              : Column(
                  children: [
                    // Statistics Card
                    if (_showStats && allQuestions.isNotEmpty)
                      _StatisticsCard(
                        statistics: _getStatistics(allQuestions),
                        onToggle: () {
                          setState(() {
                            _showStats = !_showStats;
                          });
                        },
                      ),
                    
                    // Search bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Cari pertanyaan...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    setState(() {
                                      _searchController.clear();
                                    });
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Theme.of(context).colorScheme.surface,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    
                    // Filters
                    if (_showFilters) ...[
                      // Filter chips
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _FilterChip(
                              label: 'Semua',
                              isSelected: _selectedFilter == QuestionFilter.all,
                              onTap: () {
                                setState(() {
                                  _selectedFilter = QuestionFilter.all;
                                });
                              },
                            ),
                            _FilterChip(
                              label: 'Terjawab',
                              isSelected: _selectedFilter == QuestionFilter.answered,
                              onTap: () {
                                setState(() {
                                  _selectedFilter = QuestionFilter.answered;
                                });
                              },
                            ),
                            _FilterChip(
                              label: 'Belum Dijawab',
                              isSelected: _selectedFilter == QuestionFilter.unanswered,
                              onTap: () {
                                setState(() {
                                  _selectedFilter = QuestionFilter.unanswered;
                                });
                              },
                            ),
                            _FilterChip(
                              label: 'Pertanyaan Saya',
                              isSelected: _selectedFilter == QuestionFilter.myQuestions,
                              onTap: () {
                                setState(() {
                                  _selectedFilter = QuestionFilter.myQuestions;
                                });
                              },
                            ),
                            _FilterChip(
                              label: 'Pertanyaan Partner',
                              isSelected: _selectedFilter == QuestionFilter.partnerQuestions,
                              onTap: () {
                                setState(() {
                                  _selectedFilter = QuestionFilter.partnerQuestions;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      
                      // Sort options
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          children: [
                            Text(
                              'Urutkan: ',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: SegmentedButton<QuestionSort>(
                                style: ButtonStyle(
                                  visualDensity: VisualDensity.compact,
                                  textStyle: WidgetStateProperty.all(
                                    const TextStyle(fontSize: 12),
                                  ),
                                ),
                                segments: const [
                                  ButtonSegment(
                                    value: QuestionSort.newest,
                                    label: Text('Terbaru'),
                                  ),
                                  ButtonSegment(
                                    value: QuestionSort.oldest,
                                    label: Text('Terlama'),
                                  ),
                                  ButtonSegment(
                                    value: QuestionSort.alphabetical,
                                    label: Text('A-Z'),
                                  ),
                                ],
                                selected: {_selectedSort},
                                onSelectionChanged: (Set<QuestionSort> newSelection) {
                                  setState(() {
                                    _selectedSort = newSelection.first;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const Divider(height: 1),
                    ],
                    
                    // Results count
                    if (_searchController.text.isNotEmpty || _selectedFilter != QuestionFilter.all)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
                        child: Row(
                          children: [
                            Icon(
                              Icons.filter_alt,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Ditemukan ${questions.length} pertanyaan',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    // Questions list
                    Expanded(
                      child: questions.isEmpty
                          ? EmptyStateWidget(
                              title: 'Tidak ada hasil',
                              message: 'Coba ubah filter atau kata kunci pencarian',
                              icon: Icons.search_off,
                            )
                          : RefreshIndicator(
                              onRefresh: () async {
                                setState(() {});
                              },
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: questions.length,
                                itemBuilder: (context, index) {
                                  final question = questions[index];
                                  return AnimatedListItem(
                                    index: index,
                                    child: Card(
                                      elevation: 1,
                                      margin: const EdgeInsets.only(bottom: 12),
                                      child: QuestionCard(
                                        question: question,
                                        currentUserId: _currentUserId!,
                                        partnerId: _partnerId ?? '',
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            SlidePageRoute(
                                              page: QuestionDetailScreen(
                                                question: question,
                                                currentUserId: _currentUserId!,
                                                partnerId: _partnerId ?? '',
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'questionnaire_fab',
        onPressed: () {
          Navigator.push(
            context,
            ScalePageRoute(
              page: const AddQuestionScreen(),
            ),
          ).then((_) => setState(() {}));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(
        label,
        style: const TextStyle(fontSize: 13),
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _StatisticsCard extends StatelessWidget {
  final Map<String, int> statistics;
  final VoidCallback onToggle;

  const _StatisticsCard({
    required this.statistics,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final total = statistics['total'] ?? 0;
    final answered = statistics['answered'] ?? 0;
    final percentage = total > 0 ? (answered / total * 100).toInt() : 0;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      elevation: 2,
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.bar_chart,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Statistik Pertanyaan',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _StatChip(
                              label: '$answered/$total Terjawab',
                              icon: Icons.check_circle_outline,
                              color: Colors.green,
                            ),
                            const SizedBox(width: 8),
                            _StatChip(
                              label: '$percentage%',
                              icon: Icons.percent,
                              color: Colors.blue,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (total > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: percentage / 100,
                  minHeight: 8,
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    percentage > 75
                        ? Colors.green
                        : percentage > 50
                            ? Colors.blue
                            : Colors.orange,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _StatChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
