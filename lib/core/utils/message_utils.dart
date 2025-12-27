import '../constants/constants.dart';

class MessageUtils {
  /// Determine if a message should show date separator
  static bool shouldShowDateSeparator(
    DateTime? previousMessageDate,
    DateTime currentMessageDate,
  ) {
    if (previousMessageDate == null) return true;

    return previousMessageDate.day != currentMessageDate.day ||
        previousMessageDate.month != currentMessageDate.month ||
        previousMessageDate.year != currentMessageDate.year;
  }

  /// Get input placeholder based on current language
  static String getInputPlaceholder(String language) {
    return language == AppConstants.languageEnglish
        ? AppConstants.inputPlaceholderEnglish
        : AppConstants.inputPlaceholderPidgin;
  }

  /// Validate message text
  static bool isValidMessage(String text) {
    return text.trim().isNotEmpty;
  }

  /// Truncate long text for preview
  static String truncateText(String text, {int maxLength = 100}) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  /// Clean message text (remove extra spaces, etc.)
  static String cleanMessageText(String text) {
    return text.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Generate unique message ID
  static String generateMessageId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Format message for display
  static String formatMessageForDisplay(String text) {
    return cleanMessageText(text);
  }

  /// Check if message is from user
  static bool isUserMessage(String messageType) {
    return messageType == AppConstants.messageTypeUser;
  }

  /// Check if message is from bot
  static bool isBotMessage(String messageType) {
    return messageType == AppConstants.messageTypeBot;
  }

  /// Check if message failed
  static bool isFailedMessage(String status) {
    return status == AppConstants.messageStatusFailed;
  }

  /// Check if message is sending
  static bool isSendingMessage(String status) {
    return status == AppConstants.messageStatusSending;
  }

  /// Check if message is sent
  static bool isSentMessage(String status) {
    return status == AppConstants.messageStatusSent;
  }

  /// Get opposite language
  static String getOppositeLanguage(String currentLanguage) {
    return currentLanguage == AppConstants.languageEnglish
        ? AppConstants.languagePidgin
        : AppConstants.languageEnglish;
  }

  /// Format language name for display
  static String formatLanguageName(String language) {
    switch (language) {
      case AppConstants.languageEnglish:
        return 'English 🇺🇸';
      case AppConstants.languagePidgin:
        return 'Pidgin 🇳🇬';
      default:
        return language;
    }
  }

  /// Get message count text
  static String getMessageCountText(int count) {
    if (count == 0) return 'No messages';
    if (count == 1) return '1 message';
    return '$count messages';
  }

  /// Calculate estimated reading time in seconds
  static int estimateReadingTime(String text) {
    final wordCount = text.split(RegExp(r'\s+')).length;
    // Average reading speed: 200 words per minute
    return ((wordCount / 200) * 60).ceil();
  }

  /// Extract keywords from message (for search)
  static List<String> extractKeywords(String text) {
    return text
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((word) => word.length > 3)
        .toList();
  }

  /// Check if text contains profanity (basic check)
  static bool containsProfanity(String text) {
    // Add your profanity list here
    final profanityWords = ['badword1', 'badword2']; // Example
    final lowerText = text.toLowerCase();
    return profanityWords.any((word) => lowerText.contains(word));
  }

  /// Get message status icon
  static String getMessageStatusIcon(String status) {
    switch (status) {
      case AppConstants.messageStatusSending:
        return '⏳';
      case AppConstants.messageStatusSent:
        return '✓';
      case AppConstants.messageStatusFailed:
        return '✗';
      default:
        return '';
    }
  }

  /// Get message status color name
  static String getMessageStatusColor(String status) {
    switch (status) {
      case AppConstants.messageStatusSending:
        return 'warning';
      case AppConstants.messageStatusSent:
        return 'success';
      case AppConstants.messageStatusFailed:
        return 'error';
      default:
        return 'default';
    }
  }
}
