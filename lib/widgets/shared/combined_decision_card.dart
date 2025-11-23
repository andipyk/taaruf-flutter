import 'package:flutter/material.dart';
import '../../core/utils/decision_message_helper.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/decision.dart';
import '../../features/decision/decision_screen.dart';

class CombinedDecisionCard extends StatelessWidget {
  final Decision? myDecision;
  final Decision? partnerDecision;

  const CombinedDecisionCard({
    super.key,
    required this.myDecision,
    required this.partnerDecision,
  });

  @override
  Widget build(BuildContext context) {
    // Don't show if no decisions have been made
    if (myDecision == null && partnerDecision == null) {
      return const SizedBox.shrink();
    }

    final message = DecisionMessageHelper.getMessageForDecisionStatus(
      myDecision,
      partnerDecision,
    );
    final advice = DecisionMessageHelper.getActionableAdvice(
      myDecision,
      partnerDecision,
    );

    // Determine card color based on status combination
    Color cardColor = Theme.of(context).primaryColor;
    IconData cardIcon = Icons.info_outline;

    if (myDecision != null && partnerDecision != null) {
      if (myDecision!.status == partnerDecision!.status) {
        // Same status
        cardColor = DecisionMessageHelper.getStatusColor(myDecision!.status);
        cardIcon = Icons.check_circle_outline;
      } else {
        // Different status
        cardColor = Colors.orange;
        cardIcon = Icons.warning_amber_rounded;
      }
    } else {
      // Only one decision made
      cardColor = Colors.blue;
      cardIcon = Icons.pending_outlined;
    }

    return Card(
      color: cardColor.withOpacity(0.1),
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
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: cardColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      cardIcon,
                      color: cardColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Status Keputusan Bersama',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 16),
              
              // Status comparison
              Row(
                children: [
                  Expanded(
                    child: _StatusBadge(
                      label: 'Saya',
                      decision: myDecision,
                      isMe: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    myDecision != null && partnerDecision != null &&
                            myDecision!.status == partnerDecision!.status
                        ? Icons.check_circle
                        : Icons.swap_horiz,
                    color: cardColor,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatusBadge(
                      label: 'Partner',
                      decision: partnerDecision,
                      isMe: false,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Message
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: cardColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: cardColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        message,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[800],
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Advice
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cardColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 18,
                      color: cardColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        advice,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Decision? decision;
  final bool isMe;

  const _StatusBadge({
    required this.label,
    required this.decision,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    if (decision == null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Icon(
              Icons.help_outline,
              color: Colors.grey[400],
              size: 20,
            ),
            const SizedBox(height: 2),
            Text(
              'Belum ada',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[500],
                fontSize: 11,
              ),
            ),
          ],
        ),
      );
    }

    final statusColor = DecisionMessageHelper.getStatusColor(decision!.status);
    final statusLabel = DecisionMessageHelper.getStatusLabel(decision!.status);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: statusColor.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Icon(
            Icons.check_circle,
            color: statusColor,
            size: 20,
          ),
          const SizedBox(height: 2),
          Text(
            statusLabel,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: statusColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}


