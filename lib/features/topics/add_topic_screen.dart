import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/topic.dart';
import '../../widgets/shared/success_animation.dart';

class AddTopicScreen extends ConsumerStatefulWidget {
  const AddTopicScreen({super.key});

  @override
  ConsumerState<AddTopicScreen> createState() => _AddTopicScreenState();
}

class _AddTopicScreenState extends ConsumerState<AddTopicScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;
  bool _isRecommendationsExpanded = false;
  String? _selectedRecommendedTopic;
  List<String> _existingTopicTitles = [];
  static const int _titleMaxLength = 100;
  static const int _titleMinLength = 3;
  static const int _descriptionMaxLength = 500;

  @override
  void initState() {
    super.initState();
    _loadExistingTopics();
    _titleController.addListener(() {
      setState(() {}); // Update character count
    });
    _descriptionController.addListener(() {
      setState(() {}); // Update character count
    });
  }

  Future<void> _loadExistingTopics() async {
    final repository = ref.read(topicRepositoryProvider);
    final topics = repository.getAllTopics();
    setState(() {
      _existingTopicTitles = topics.map((t) => t.title).toList();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Judul topik tidak boleh kosong';
    }
    if (value.trim().length < _titleMinLength) {
      return 'Judul topik minimal $_titleMinLength karakter';
    }
    if (value.length > _titleMaxLength) {
      return 'Judul topik maksimal $_titleMaxLength karakter';
    }
    return null;
  }

  String? _validateDescription(String? value) {
    if (value != null && value.length > _descriptionMaxLength) {
      return 'Deskripsi maksimal $_descriptionMaxLength karakter';
    }
    return null;
  }

  void _selectRecommendedTopic(String title, String description) {
    if (_existingTopicTitles.contains(title)) return;
    
    setState(() {
      if (_selectedRecommendedTopic == title) {
        // Deselect
        _selectedRecommendedTopic = null;
        _titleController.clear();
        _descriptionController.clear();
      } else {
        // Select and auto-fill both title and description
        _selectedRecommendedTopic = title;
        _titleController.text = title;
        _descriptionController.text = description;
      }
    });
  }

  Widget _buildRecommendedTopics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Toggle Button
        InkWell(
          onTap: () {
            setState(() {
              _isRecommendationsExpanded = !_isRecommendationsExpanded;
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.05),
              border: Border.all(
                color: Theme.of(context).primaryColor.withOpacity(0.2),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: Theme.of(context).primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Lihat Rekomendasi Topik',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: _isRecommendationsExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Animated Recommendations Section
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: _isRecommendationsExpanded
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Text(
                      'Pilih dari topik yang direkomendasikan atau buat topik custom',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppConstants.recommendedTopics.entries.map((entry) {
                        final title = entry.key;
                        final description = entry.value;
                        final isExisting = _existingTopicTitles.contains(title);
                        final isSelected = _selectedRecommendedTopic == title;
                        
                        return FilterChip(
                          label: Text(title),
                          selected: isSelected,
                          onSelected: isExisting ? null : (_) => _selectRecommendedTopic(title, description),
                          avatar: isExisting 
                            ? const Icon(Icons.check, size: 18)
                            : null,
                          backgroundColor: isExisting ? Colors.grey[200] : null,
                          selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                          checkmarkColor: Theme.of(context).primaryColor,
                          tooltip: isExisting ? 'Topik ini sudah ditambahkan' : 'Pilih topik ini',
                        );
                      }).toList(),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
        
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 16),
      ],
    );
  }

  Future<void> _saveTopic() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final topic = Topic(
        id: const Uuid().v4(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        isPredefined: false,
        isDiscussed: false,
      );

      final repository = ref.read(topicRepositoryProvider);
      await repository.saveTopic(topic);

      if (mounted) {
        // Show success animation
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => Dialog(
            backgroundColor: Colors.transparent,
            child: SuccessCheckmark(),
          ),
        );
        
        // Close dialog and navigate back after animation
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) {
            Navigator.pop(context); // Close success dialog
            Navigator.pop(context, true); // Close form
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 8),
                    Text('Topik berhasil ditambahkan'),
                  ],
                ),
                backgroundColor: Colors.green,
              ),
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleLength = _titleController.text.length;
    final descriptionLength = _descriptionController.text.length;
    final isTitleValid = titleLength >= _titleMinLength && titleLength <= _titleMaxLength;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Topik'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Buat Topik Baru',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tambahkan topik penting untuk didiskusikan',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 32),
                
                // Recommended Topics Section
                _buildRecommendedTopics(),
                
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: 'Judul Topik',
                    hintText: 'Contoh: Agama & Ibadah',
                    border: const OutlineInputBorder(),
                    helperText: 'Minimal $_titleMinLength karakter, maksimal $_titleMaxLength karakter',
                    suffixText: '$titleLength / $_titleMaxLength',
                    suffixStyle: TextStyle(
                      color: isTitleValid ? Colors.grey : Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                    errorMaxLines: 2,
                  ),
                  maxLength: _titleMaxLength,
                  buildCounter: (context, {required currentLength, required isFocused, maxLength}) {
                    return const SizedBox.shrink(); // Hide default counter
                  },
                  validator: _validateTitle,
                  onChanged: (value) {
                    // Trigger validation on change
                    if (_formKey.currentState != null) {
                      _formKey.currentState!.validate();
                    }
                  },
                ),
                const SizedBox(height: 24),
                
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi (Opsional)',
                    hintText: 'Tambahkan deskripsi atau poin-poin diskusi...',
                    border: const OutlineInputBorder(),
                    helperText: 'Maksimal $_descriptionMaxLength karakter',
                    suffixText: descriptionLength > 0 ? '$descriptionLength / $_descriptionMaxLength' : null,
                    suffixStyle: TextStyle(
                      color: descriptionLength > _descriptionMaxLength ? Colors.red : Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                    errorMaxLines: 2,
                  ),
                  maxLines: 4,
                  maxLength: _descriptionMaxLength,
                  buildCounter: (context, {required currentLength, required isFocused, maxLength}) {
                    return const SizedBox.shrink(); // Hide default counter
                  },
                  validator: _validateDescription,
                  onChanged: (value) {
                    // Trigger validation on change
                    if (_formKey.currentState != null) {
                      _formKey.currentState!.validate();
                    }
                  },
                ),
                const SizedBox(height: 32),
                
                ElevatedButton(
                  onPressed: _isLoading || !isTitleValid ? null : _saveTopic,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan Topik'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
