import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/topic.dart';
import '../../widgets/shared/topic_card.dart';
import '../../widgets/shared/empty_state.dart';
import '../../widgets/shared/animated_list_item.dart';
import '../../core/utils/page_transitions.dart';
import 'topic_detail_screen.dart';
import 'add_topic_screen.dart';

enum TopicFilter { all, discussed, pending, predefined, custom }
enum TopicSort { newest, oldest, alphabetical }

class TopicsScreen extends ConsumerStatefulWidget {
  const TopicsScreen({super.key});

  @override
  ConsumerState<TopicsScreen> createState() => _TopicsScreenState();
}

class _TopicsScreenState extends ConsumerState<TopicsScreen> {
  final TextEditingController _searchController = TextEditingController();
  TopicFilter _selectedFilter = TopicFilter.all;
  TopicSort _selectedSort = TopicSort.newest;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _initializePredefinedTopics();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initializePredefinedTopics() async {
    final repository = ref.read(topicRepositoryProvider);
    final existingTopics = repository.getPredefinedTopics();
    
    // Create predefined topics if they don't exist
    if (existingTopics.isEmpty) {
      for (final topicTitle in AppConstants.predefinedTopics) {
        final topic = Topic(
          id: const Uuid().v4(),
          title: topicTitle,
          isPredefined: true,
          isDiscussed: false,
        );
        await repository.saveTopic(topic);
      }
      if (mounted) {
        setState(() {});
      }
    }
  }

  List<Topic> _filterAndSortTopics(List<Topic> topics) {
    var filtered = topics;

    // Search filter
    if (_searchController.text.isNotEmpty) {
      final searchLower = _searchController.text.toLowerCase();
      filtered = filtered.where((t) {
        return t.title.toLowerCase().contains(searchLower) ||
            (t.description?.toLowerCase().contains(searchLower) ?? false);
      }).toList();
    }

    // Status filter
    switch (_selectedFilter) {
      case TopicFilter.discussed:
        filtered = filtered.where((t) => t.isDiscussed).toList();
        break;
      case TopicFilter.pending:
        filtered = filtered.where((t) => !t.isDiscussed).toList();
        break;
      case TopicFilter.predefined:
        filtered = filtered.where((t) => t.isPredefined).toList();
        break;
      case TopicFilter.custom:
        filtered = filtered.where((t) => !t.isPredefined).toList();
        break;
      case TopicFilter.all:
        break;
    }

    // Sort
    switch (_selectedSort) {
      case TopicSort.newest:
        // Sort by discussed date if available, otherwise by creation
        filtered.sort((a, b) {
          if (a.isDiscussed && b.isDiscussed && a.discussedAt != null && b.discussedAt != null) {
            return b.discussedAt!.compareTo(a.discussedAt!);
          }
          return 0;
        });
        break;
      case TopicSort.oldest:
        filtered.sort((a, b) {
          if (a.isDiscussed && b.isDiscussed && a.discussedAt != null && b.discussedAt != null) {
            return a.discussedAt!.compareTo(b.discussedAt!);
          }
          return 0;
        });
        break;
      case TopicSort.alphabetical:
        filtered.sort((a, b) => a.title.compareTo(b.title));
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final topicRepository = ref.watch(topicRepositoryProvider);
    final allTopics = topicRepository.getAllTopics();
    final topics = _filterAndSortTopics(allTopics);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Topik Diskusi'),
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_list : Icons.filter_list_off),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
            tooltip: _showFilters ? 'Sembunyikan Filter' : 'Tampilkan Filter',
          ),
        ],
      ),
      body: allTopics.isEmpty
          ? EmptyStateWidget(
              title: 'Belum ada topik',
              message: 'Mulai diskusi dengan menambahkan topik penting untuk dibahas bersama partner',
              icon: Icons.topic_outlined,
              actionLabel: 'Tambah Topik',
              onAction: () {
                Navigator.push(
                  context,
                  SlidePageRoute(
                    page: const AddTopicScreen(),
                  ),
                ).then((_) => setState(() {}));
              },
            )
          : Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari topik...',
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
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                
                // Filters
                if (_showFilters) ...[
                  // Filter chips
                  SizedBox(
                    height: 50,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _FilterChip(
                          label: 'Semua',
                          isSelected: _selectedFilter == TopicFilter.all,
                          onTap: () {
                            setState(() {
                              _selectedFilter = TopicFilter.all;
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Sudah Didiskusikan',
                          isSelected: _selectedFilter == TopicFilter.discussed,
                          onTap: () {
                            setState(() {
                              _selectedFilter = TopicFilter.discussed;
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Belum Didiskusikan',
                          isSelected: _selectedFilter == TopicFilter.pending,
                          onTap: () {
                            setState(() {
                              _selectedFilter = TopicFilter.pending;
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Predefined',
                          isSelected: _selectedFilter == TopicFilter.predefined,
                          onTap: () {
                            setState(() {
                              _selectedFilter = TopicFilter.predefined;
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Custom',
                          isSelected: _selectedFilter == TopicFilter.custom,
                          onTap: () {
                            setState(() {
                              _selectedFilter = TopicFilter.custom;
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
                        const Text('Urutkan: '),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SegmentedButton<TopicSort>(
                            segments: const [
                              ButtonSegment(
                                value: TopicSort.newest,
                                label: Text('Terbaru'),
                              ),
                              ButtonSegment(
                                value: TopicSort.oldest,
                                label: Text('Terlama'),
                              ),
                              ButtonSegment(
                                value: TopicSort.alphabetical,
                                label: Text('A-Z'),
                              ),
                            ],
                            selected: {_selectedSort},
                            onSelectionChanged: (Set<TopicSort> newSelection) {
                              setState(() {
                                _selectedSort = newSelection.first;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                // Results count
                if (_searchController.text.isNotEmpty || _selectedFilter != TopicFilter.all)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      'Ditemukan ${topics.length} topik',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                
                // Topics list
                Expanded(
                  child: topics.isEmpty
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
                            itemCount: topics.length,
                            itemBuilder: (context, index) {
                              final topic = topics[index];
                              return AnimatedListItem(
                                index: index,
                                child: TopicCard(
                                  topic: topic,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      SlidePageRoute(
                                        page: TopicDetailScreen(topic: topic),
                                      ),
                                    ).then((_) => setState(() {}));
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'topics_fab',
        onPressed: () {
          Navigator.push(
            context,
            ScalePageRoute(
              page: const AddTopicScreen(),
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
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
    );
  }
}
