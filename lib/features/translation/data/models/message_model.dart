import 'package:isar_community/isar.dart';

part 'message_model.g.dart';

@collection
class MessageModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String messageId;

  late String text;

  @Index()
  late String type; // 'user' or 'bot'

  late String status; // 'sending', 'sent', 'failed'

  late String sourceLanguage;

  late String targetLanguage;

  @Index()
  late DateTime timestamp;

  String? translatedText;

  String? errorMessage;

  bool isVoiceMessage;

  MessageModel({
    required this.messageId,
    required this.text,
    required this.type,
    required this.status,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.timestamp,
    this.translatedText,
    this.errorMessage,
    this.isVoiceMessage = false,
  });

  // Factory constructor for creating a user message
  factory MessageModel.userMessage({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
    bool isVoice = false,
  }) {
    final now = DateTime.now();
    return MessageModel(
      messageId: now.millisecondsSinceEpoch.toString(),
      text: text,
      type: 'user',
      status: 'sending',
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      timestamp: now,
      isVoiceMessage: isVoice,
    );
  }

  // Factory constructor for creating a bot message
  factory MessageModel.botMessage({
    required String originalText,
    required String translatedText,
    required String sourceLanguage,
    required String targetLanguage,
    required String userMessageId,
  }) {
    final now = DateTime.now();
    return MessageModel(
      messageId: '${userMessageId}_bot',
      text: originalText,
      type: 'bot',
      status: 'sent',
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      timestamp: now,
      translatedText: translatedText,
      isVoiceMessage: false,
    );
  }

  // Copy with method
  MessageModel copyWith({
    String? messageId,
    String? text,
    String? type,
    String? status,
    String? sourceLanguage,
    String? targetLanguage,
    DateTime? timestamp,
    String? translatedText,
    String? errorMessage,
    bool? isVoiceMessage,
  }) {
    return MessageModel(
      messageId: messageId ?? this.messageId,
      text: text ?? this.text,
      type: type ?? this.type,
      status: status ?? this.status,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      timestamp: timestamp ?? this.timestamp,
      translatedText: translatedText ?? this.translatedText,
      errorMessage: errorMessage ?? this.errorMessage,
      isVoiceMessage: isVoiceMessage ?? this.isVoiceMessage,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'messageId': messageId,
      'text': text,
      'type': type,
      'status': status,
      'sourceLanguage': sourceLanguage,
      'targetLanguage': targetLanguage,
      'timestamp': timestamp.toIso8601String(),
      'translatedText': translatedText,
      'errorMessage': errorMessage,
      'isVoiceMessage': isVoiceMessage,
    };
  }

  // Create from JSON
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      messageId: json['messageId'] as String,
      text: json['text'] as String,
      type: json['type'] as String,
      status: json['status'] as String,
      sourceLanguage: json['sourceLanguage'] as String,
      targetLanguage: json['targetLanguage'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      translatedText: json['translatedText'] as String?,
      errorMessage: json['errorMessage'] as String?,
      isVoiceMessage: json['isVoiceMessage'] as bool? ?? false,
    );
  }

  @override
  String toString() {
    return 'MessageModel(id: $id, messageId: $messageId, text: $text, type: $type, status: $status)';
  }
}
