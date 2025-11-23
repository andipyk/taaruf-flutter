import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/milestone.dart';
import '../../data/local_storage/pairing_storage.dart';
import '../../core/utils/date_formatter.dart';
import '../../widgets/shared/empty_state.dart';
import '../../widgets/shared/animated_list_item.dart';
import '../../core/utils/page_transitions.dart';
import 'add_milestone_screen.dart';

class TimelineScreen extends ConsumerStatefulWidget {
  const TimelineScreen({super.key});

  @override
  ConsumerState<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends ConsumerState<TimelineScreen> {
  @override
  void initState() {
    super.initState();
    _checkAndCreateAutoMilestones();
  }

  Future<void> _checkAndCreateAutoMilestones() async {
    final repository = ref.read(milestoneRepositoryProvider);
    final existingMilestones = repository.getAllMilestones();
    
    // Check for first connection milestone
    final pairingInfo = await PairingStorage.getPairingInfo();
    if (pairingInfo != null && pairingInfo.isPaired()) {
      final hasFirstConnection = existingMilestones.any(
        (m) => m.type == AppConstants.milestoneTypeAuto && m.title == 'First Connection',
      );
      
      if (!hasFirstConnection) {
        final milestone = Milestone(
          id: const Uuid().v4(),
          title: 'First Connection',
          description: 'Kedua orang terhubung untuk pertama kali',
          date: pairingInfo.pairedAt,
          type: AppConstants.milestoneTypeAuto,
        );
        await repository.saveMilestone(milestone);
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final milestoneRepository = ref.watch(milestoneRepositoryProvider);
    final milestones = milestoneRepository.getAllMilestones();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Timeline'),
      ),
      body: milestones.isEmpty
          ? EmptyStateWidget(
              title: 'Belum ada milestone',
              message: 'Milestone akan otomatis dibuat saat ada aktivitas. Anda juga bisa menambahkan milestone custom untuk menandai momen penting',
              icon: Icons.timeline_outlined,
              actionLabel: 'Tambah Milestone',
              onAction: () {
                Navigator.push(
                  context,
                  SlidePageRoute(
                    page: const AddMilestoneScreen(),
                  ),
                ).then((_) => setState(() {}));
              },
            )
          : RefreshIndicator(
              onRefresh: () async {
                setState(() {});
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: milestones.length,
                itemBuilder: (context, index) {
                  final milestone = milestones[index];
                  final isLast = index == milestones.length - 1;
                  
                  return AnimatedListItem(
                    index: index,
                    child: _TimelineItem(
                      milestone: milestone,
                      isLast: isLast,
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('timeline_fab'),
        heroTag: 'timeline_fab',
        onPressed: () {
          Navigator.push(
            context,
            ScalePageRoute(
              page: const AddMilestoneScreen(),
            ),
          ).then((_) => setState(() {}));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final Milestone milestone;
  final bool isLast;

  const _TimelineItem({
    required this.milestone,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline Line
        Column(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: milestone.isAuto ? Theme.of(context).primaryColor : AppTheme.secondaryColor,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 80,
                color: Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 16),
        
        // Content
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (milestone.isAuto)
                        Chip(
                          label: const Text('Auto', style: TextStyle(fontSize: 12)),
                          backgroundColor: Theme.of(context).primaryColorLight.withOpacity(0.3),
                        )
                      else
                        Chip(
                          label: const Text('Custom', style: TextStyle(fontSize: 12)),
                          backgroundColor: AppTheme.secondaryLight.withOpacity(0.3),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    milestone.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    milestone.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateFormatter.formatDate(milestone.date),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

