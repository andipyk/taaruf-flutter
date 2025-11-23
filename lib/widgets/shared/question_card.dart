import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/question.dart';

class QuestionCard extends StatelessWidget {
  final Question question;
  final String currentUserId;
  final String partnerId;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const QuestionCard({
    super.key,
    required this.question,
    required this.currentUserId,
    required this.partnerId,
    this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isMyQuestion = question.createdBy == currentUserId;
    final myAnswer = question.getAnswerBy(currentUserId);
    final partnerAnswer = question.getAnswerBy(partnerId);
    final isAnswered = myAnswer != null;
    final partnerHasAnswered = partnerAnswer != null;
    final bothAnswered = isAnswered && partnerHasAnswered;

    return Card(
      elevation: bothAnswered ? 2 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: bothAnswered
                ? Border.all(color: Colors.green.withOpacity(0.3), width: 1.5)
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with badges
                Row(
                  children: [
                    if (question.category != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColorLight.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          question.category!,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      ),
                    const Spacer(),
                    if (bothAnswered)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, size: 14, color: Colors.green[700]),
                            const SizedBox(width: 4),
                            Text(
                              'Selesai',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Colors.green[700],
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (isAnswered)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.pending, size: 14, color: Colors.orange[700]),
                            const SizedBox(width: 4),
                            Text(
                              'Menunggu Partner',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Colors.orange[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(width: 8),
                    if (isMyQuestion)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.secondaryLight.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Saya',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColorLight.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Partner',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Question text with preview
                Text(
                  question.questionText,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                
                // Status indicators
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _StatusIndicator(
                      icon: isAnswered ? Icons.check_circle : Icons.radio_button_unchecked,
                      label: isAnswered ? 'Sudah dijawab' : 'Belum dijawab',
                      color: isAnswered ? Colors.green : Colors.grey,
                    ),
                    if (partnerHasAnswered)
                      _StatusIndicator(
                        icon: Icons.visibility,
                        label: 'Partner sudah menjawab',
                        color: Theme.of(context).primaryColor,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatusIndicator({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: color,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          softWrap: false,
        ),
      ],
    );
  }
}
