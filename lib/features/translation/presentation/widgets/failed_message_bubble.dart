import 'package:flutter/material.dart';
import '../../data/models/message_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class FailedMessageBubble extends StatelessWidget {
  final MessageModel message;
  final VoidCallback onRetry;

  const FailedMessageBubble({
    Key? key,
    required this.message,
    required this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.8,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.9),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(4),
                      ),
                      border: Border.all(
                        color: AppColors.error.withOpacity(0.5),
                        width: 2,
                      ),
                    ),
                    child: Opacity(
                      opacity: 0.8,
                      child: Text(
                        message.text,
                        style: AppTextStyles.messageTextWhite,
                      ),
                    ),
                  ),
                  // Error indicator
                  Positioned(
                    left: -8,
                    bottom: -8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.priority_high,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Error message and retry
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Delivery failed',
                    style: AppTextStyles.captionSmall.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.error, size: 14, color: AppColors.error),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // User avatar (grayed out)
        Opacity(
          opacity: 0.6,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.3),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderLight, width: 2),
            ),
            child: const Icon(Icons.person, size: 18, color: Colors.grey),
          ),
        ),
      ],
    );
  }
}
