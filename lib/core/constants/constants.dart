class AppConstants {
  // API Configuration
  static const String translationApiBaseUrl = 'https://your-api-url.com';
  static const String translateEndpoint = '/api/translate';

  // API Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Database
  static const String databaseName = 'pidgin_translator_db';

  // Languages
  static const String languageEnglish = 'en';
  static const String languagePidgin = 'pidgin';

  // Message Types
  static const String messageTypeUser = 'user';
  static const String messageTypeBot = 'bot';

  // Message Status
  static const String messageStatusSending = 'sending';
  static const String messageStatusSent = 'sent';
  static const String messageStatusFailed = 'failed';

  // UI Constants
  static const double maxMessageWidth = 0.85;
  static const int messagesPerPage = 50;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Error Messages
  static const String errorNetwork =
      'Connection lost. Check your network settings.';
  static const String errorTranslation =
      'Translation failed. Please try again.';
  static const String errorGeneric = 'Something went wrong. Please try again.';

  // Success Messages
  static const String successMessageSent = 'Message sent successfully';

  // Placeholders
  static const String inputPlaceholderEnglish = 'Type in English...';
  static const String inputPlaceholderPidgin = 'Type in Pidgin...';
}
