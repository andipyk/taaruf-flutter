import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/topic.dart';
import '../../core/utils/date_formatter.dart';

class TopicDetailScreen extends ConsumerStatefulWidget {
  final Topic topic;

  const TopicDetailScreen({
    super.key,
    required this.topic,
  });

  @override
  ConsumerState<TopicDetailScreen> createState() => _TopicDetailScreenState();
}

class _TopicDetailScreenState extends ConsumerState<TopicDetailScreen> {
  final _notesController = TextEditingController();
  bool _isLoading = false;
  late Topic _currentTopic;

  @override
  void initState() {
    super.initState();
    _currentTopic = widget.topic;
    _notesController.text = widget.topic.discussionNotes ?? '';
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _markAsDiscussed() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final repository = ref.read(topicRepositoryProvider);
      await repository.markAsDiscussed(
        _currentTopic.id,
        _notesController.text.trim(),
      );

      final updatedTopic = repository.getTopicById(_currentTopic.id);
      if (updatedTopic != null) {
        setState(() {
          _currentTopic = updatedTopic;
          _isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Topik ditandai sebagai sudah didiskusikan')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _markAsPending() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final repository = ref.read(topicRepositoryProvider);
      await repository.markAsPending(_currentTopic.id);

      final updatedTopic = repository.getTopicById(_currentTopic.id);
      if (updatedTopic != null) {
        setState(() {
          _currentTopic = updatedTopic;
          _notesController.text = '';
          _isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Topik ditandai sebagai pending')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Topik'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Topic Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (_currentTopic.isPredefined)
                            Chip(
                              label: const Text('Predefined'),
                              backgroundColor: Theme.of(context).primaryColorLight.withOpacity(0.3),
                            ),
                          const Spacer(),
                          Chip(
                            label: Text(_currentTopic.isDiscussed ? 'Sudah Didiskusikan' : 'Pending'),
                            backgroundColor: _currentTopic.isDiscussed
                                ? Colors.green.withOpacity(0.3)
                                : Colors.orange.withOpacity(0.3),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _currentTopic.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (_currentTopic.description != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _currentTopic.description!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                      if (_currentTopic.discussedAt != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Didiskusikan: ${DateFormatter.formatDate(_currentTopic.discussedAt!)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Notes Section
              Text(
                'Catatan Diskusi',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(
                  hintText: 'Tulis poin-poin penting dari diskusi...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 8,
                enabled: !_isLoading,
              ),
              const SizedBox(height: 24),
              
              // Action Buttons
              if (_currentTopic.isDiscussed)
                OutlinedButton(
                  onPressed: _isLoading ? null : _markAsPending,
                  child: const Text('Tandai Sebagai Pending'),
                )
              else
                ElevatedButton(
                  onPressed: _isLoading ? null : _markAsDiscussed,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Tandai Sebagai Sudah Didiskusikan'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

