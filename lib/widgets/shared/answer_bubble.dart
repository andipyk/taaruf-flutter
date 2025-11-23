import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/answer.dart';

class AnswerBubble extends StatelessWidget {
  final Answer answer;
  final bool isMe;
  final String label; // "Saya" or "Partner"

  const AnswerBubble({
    super.key,
    required this.answer,
    required this.isMe,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Avatar for partner (left side)
          if (!isMe) ...[
            _buildAvatar(context),
            const SizedBox(width: 8),
          ],
          
          // Bubble content
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              decoration: BoxDecoration(
                color: isMe 
                    ? Theme.of(context).primaryColor 
                    : Theme.of(context).primaryColorLight.withOpacity(0.2),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(4),
                  bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(16),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Label
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isMe ? Colors.white.withOpacity(0.8) : Theme.of(context).primaryColorDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  
                  // Answer text
                  Text(
                    answer.answerText,
                    style: TextStyle(
                      fontSize: 15,
                      color: isMe ? Colors.white : AppTheme.textPrimary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  
                  // Timestamp
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 12,
                        color: isMe ? Colors.white.withOpacity(0.7) : Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormatter.formatDateTime(answer.answeredAt),
                        style: TextStyle(
                          fontSize: 11,
                          color: isMe ? Colors.white.withOpacity(0.7) : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Avatar for me (right side)
          if (isMe) ...[
            const SizedBox(width: 8),
            _buildAvatar(context),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isMe ? AppTheme.secondaryColor : Theme.of(context).primaryColorLight,
        shape: BoxShape.circle,
      ),
      child: Icon(
        isMe ? Icons.person : Icons.favorite,
        size: 20,
        color: Colors.white,
      ),
    );
  }
}


