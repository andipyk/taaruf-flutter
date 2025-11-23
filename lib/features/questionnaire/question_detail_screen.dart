import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/question.dart';
import '../../data/models/answer.dart';
import '../../core/utils/date_formatter.dart';
import '../../widgets/shared/answer_bubble.dart';

class QuestionDetailScreen extends ConsumerStatefulWidget {
  final Question question;
  final String currentUserId;
  final String partnerId;

  const QuestionDetailScreen({
    super.key,
    required this.question,
    required this.currentUserId,
    required this.partnerId,
  });

  @override
  ConsumerState<QuestionDetailScreen> createState() => _QuestionDetailScreenState();
}

class _QuestionDetailScreenState extends ConsumerState<QuestionDetailScreen> {
  final _answerController = TextEditingController();
  bool _isLoading = false;
  Answer? _myAnswer;
  Answer? _partnerAnswer;
  static const int _maxLength = 1000;
  static const int _minLength = 10;

  @override
  void initState() {
    super.initState();
    _loadAnswers();
    _answerController.addListener(() {
      setState(() {}); // Update character count
    });
  }

  void _loadAnswers() {
    _myAnswer = widget.question.getAnswerBy(widget.currentUserId);
    _partnerAnswer = widget.question.getAnswerBy(widget.partnerId);
    if (_myAnswer != null) {
      _answerController.text = _myAnswer!.answerText;
    }
  }

  Future<void> _saveAnswer() async {
    final answerText = _answerController.text.trim();
    if (answerText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jawaban tidak boleh kosong'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (answerText.length < _minLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Jawaban minimal $_minLength karakter'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final answer = Answer(
        questionId: widget.question.id,
        answeredBy: widget.currentUserId,
        answerText: _answerController.text.trim(),
        answeredAt: DateTime.now(),
      );

      final repository = ref.read(questionRepositoryProvider);
      
      if (_myAnswer != null) {
        await repository.updateAnswer(answer);
      } else {
        await repository.addAnswer(answer);
      }

      if (mounted) {
        setState(() {
          _myAnswer = answer;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Jawaban berhasil disimpan'),
              ],
            ),
            backgroundColor: Colors.green,
          ),
        );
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
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Combine and sort answers chronologically
    final List<Map<String, dynamic>> allAnswers = [];
    
    if (_myAnswer != null) {
      allAnswers.add({
        'answer': _myAnswer!,
        'isMe': true,
        'label': 'Saya',
      });
    }
    
    if (_partnerAnswer != null) {
      allAnswers.add({
        'answer': _partnerAnswer!,
        'isMe': false,
        'label': 'Partner',
      });
    }
    
    // Sort by timestamp (oldest first)
    allAnswers.sort((a, b) => 
      (a['answer'] as Answer).answeredAt.compareTo((b['answer'] as Answer).answeredAt)
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pertanyaan'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Question Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.question.category != null)
                        Chip(
                          label: Text(widget.question.category!),
                          backgroundColor: Theme.of(context).primaryColorLight.withOpacity(0.3),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        widget.question.questionText,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Dibuat: ${DateFormatter.formatDate(widget.question.createdAt)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Input Section
              Text(
                'Tulis Jawaban Anda',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _answerController,
                decoration: InputDecoration(
                  hintText: 'Tulis jawaban Anda...',
                  border: const OutlineInputBorder(),
                  helperText: 'Minimal $_minLength karakter, maksimal $_maxLength karakter',
                  suffixText: '${_answerController.text.length} / $_maxLength',
                  suffixStyle: TextStyle(
                    color: _answerController.text.length > _maxLength ||
                            (_answerController.text.isNotEmpty &&
                                _answerController.text.length < _minLength)
                        ? Colors.red
                        : Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                maxLines: 6,
                maxLength: _maxLength,
                buildCounter: (context, {required currentLength, required isFocused, maxLength}) {
                  return const SizedBox.shrink(); // Hide default counter
                },
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveAnswer,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_myAnswer == null ? 'Simpan Jawaban' : 'Update Jawaban'),
              ),
              const SizedBox(height: 32),
              
              // Chat Bubbles Section
              if (allAnswers.isNotEmpty) ...[
                Row(
                  children: [
                    Text(
                      'Percakapan',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColorLight.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${allAnswers.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Chat bubbles list
                ...allAnswers.map((answerData) {
                  return AnswerBubble(
                    answer: answerData['answer'] as Answer,
                    isMe: answerData['isMe'] as bool,
                    label: answerData['label'] as String,
                  );
                }).toList(),
              ] else ...[
                // Empty state
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Belum ada jawaban',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Mulai dengan menulis jawaban Anda di atas',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[500],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

