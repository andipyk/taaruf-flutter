import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/question.dart';
import '../../data/local_storage/pairing_storage.dart';
import '../../widgets/shared/success_animation.dart';

class AddQuestionScreen extends ConsumerStatefulWidget {
  const AddQuestionScreen({super.key});

  @override
  ConsumerState<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends ConsumerState<AddQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  String? _selectedCategory;
  bool _isLoading = false;
  bool _isRecommendationsExpanded = false;
  String? _selectedRecommendedQuestion;
  static const int _maxLength = 500;
  static const int _minLength = 10;

  @override
  void initState() {
    super.initState();
    _questionController.addListener(() {
      setState(() {}); // Update character count
    });
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  String? _validateQuestion(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Pertanyaan tidak boleh kosong';
    }
    if (value.trim().length < _minLength) {
      return 'Pertanyaan minimal $_minLength karakter';
    }
    if (value.length > _maxLength) {
      return 'Pertanyaan maksimal $_maxLength karakter';
    }
    return null;
  }

  void _selectRecommendedQuestion(String question) {
    setState(() {
      if (_selectedRecommendedQuestion == question) {
        // Deselect
        _selectedRecommendedQuestion = null;
        _questionController.clear();
      } else {
        // Select and auto-fill question text
        _selectedRecommendedQuestion = question;
        _questionController.text = question;
      }
    });
  }

  List<String> _getRecommendedQuestions() {
    // If a category is selected, show only questions for that category
    if (_selectedCategory != null && 
        AppConstants.recommendedQuestionsByCategory.containsKey(_selectedCategory)) {
      return AppConstants.recommendedQuestionsByCategory[_selectedCategory!] ?? [];
    }
    
    // Otherwise, show all recommended questions
    final allQuestions = <String>[];
    for (final questions in AppConstants.recommendedQuestionsByCategory.values) {
      allQuestions.addAll(questions);
    }
    return allQuestions;
  }

  Widget _buildRecommendedQuestions() {
    final recommendedQuestions = _getRecommendedQuestions();
    
    if (recommendedQuestions.isEmpty) {
      return const SizedBox.shrink();
    }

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
                    'Lihat Rekomendasi Pertanyaan',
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
                      _selectedCategory != null
                          ? 'Pertanyaan yang direkomendasikan untuk kategori $_selectedCategory'
                          : 'Pilih dari pertanyaan yang direkomendasikan atau buat pertanyaan custom',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...recommendedQuestions.map((question) {
                      final isSelected = _selectedRecommendedQuestion == question;
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: () => _selectRecommendedQuestion(question),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected 
                                  ? Theme.of(context).primaryColor.withOpacity(0.1)
                                  : Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected 
                                    ? Theme.of(context).primaryColor
                                    : Colors.grey[300]!,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    question,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: isSelected 
                                          ? Theme.of(context).primaryColor
                                          : Colors.black87,
                                      fontWeight: isSelected 
                                          ? FontWeight.w600 
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle,
                                    color: Theme.of(context).primaryColor,
                                    size: 20,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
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

  Future<void> _saveQuestion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final userId = await PairingStorage.getCurrentUserId();
      if (userId == null) {
        throw Exception('User ID not found');
      }

      final question = Question(
        id: const Uuid().v4(),
        createdBy: userId,
        questionText: _questionController.text.trim(),
        category: _selectedCategory,
        createdAt: DateTime.now(),
        answers: [],
      );

      final repository = ref.read(questionRepositoryProvider);
      await repository.saveQuestion(question);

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
                    Text('Pertanyaan berhasil ditambahkan'),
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
    final currentLength = _questionController.text.length;
    final isValid = currentLength >= _minLength && currentLength <= _maxLength;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Pertanyaan'),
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
                  'Buat Pertanyaan Baru',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Buat pertanyaan untuk saling mengenal',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 32),
                
                // Category selector (moved up for better UX)
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Kategori (Opsional)',
                    border: OutlineInputBorder(),
                    helperText: 'Pilih kategori untuk melihat rekomendasi pertanyaan',
                  ),
                  items: AppConstants.questionCategories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value;
                      // Reset recommendations when category changes
                      _isRecommendationsExpanded = false;
                      _selectedRecommendedQuestion = null;
                    });
                  },
                ),
                const SizedBox(height: 24),
                
                // Recommended Questions Section
                _buildRecommendedQuestions(),
                
                TextFormField(
                  controller: _questionController,
                  decoration: InputDecoration(
                    labelText: 'Pertanyaan',
                    hintText: 'Masukkan pertanyaan Anda...',
                    border: const OutlineInputBorder(),
                    helperText: 'Minimal $_minLength karakter, maksimal $_maxLength karakter',
                    suffixText: '$currentLength / $_maxLength',
                    suffixStyle: TextStyle(
                      color: isValid ? Colors.grey : Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                    errorMaxLines: 2,
                  ),
                  maxLines: 4,
                  maxLength: _maxLength,
                  buildCounter: (context, {required currentLength, required isFocused, maxLength}) {
                    return const SizedBox.shrink(); // Hide default counter
                  },
                  validator: _validateQuestion,
                  onChanged: (value) {
                    // Trigger validation on change
                    if (_formKey.currentState != null) {
                      _formKey.currentState!.validate();
                    }
                  },
                ),
                const SizedBox(height: 32),
                
                ElevatedButton(
                  onPressed: _isLoading || !isValid ? null : _saveQuestion,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan Pertanyaan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
