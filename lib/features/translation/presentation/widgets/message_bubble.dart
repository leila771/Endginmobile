import 'package:flutter/material.dart';
import '../../data/models/message_model.dart';
import '../../../../core/constants/constants.dart';
import 'user_message_bubble.dart';
import 'bot_message_bubble.dart';
import 'failed_message_bubble.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final Function(String) onRetry;

  const MessageBubble({Key? key, required this.message, required this.onRetry})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Check if message is user type
    if (message.type == AppConstants.messageTypeUser) {
      // Check if failed
      if (message.status == AppConstants.messageStatusFailed) {
        return FailedMessageBubble(
          message: message,
          onRetry: () => onRetry(message.messageId),
        );
      }
      return UserMessageBubble(message: message);
    }

    // Bot message
    return BotMessageBubble(message: message);
  }
}
