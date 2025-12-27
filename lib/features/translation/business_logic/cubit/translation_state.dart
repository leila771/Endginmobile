part of 'translation_cubit.dart';

sealed class TranslationState extends Equatable {
  const TranslationState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class TranslationInitial extends TranslationState {
  const TranslationInitial();
}

/// Loading historical messages
class TranslationLoadingHistory extends TranslationState {
  const TranslationLoadingHistory();
}

/// Messages loaded successfully
class TranslationLoaded extends TranslationState {
  final List<MessageModel> messages;
  final String currentLanguage;
  final bool isTranslating;

  const TranslationLoaded({
    required this.messages,
    required this.currentLanguage,
    this.isTranslating = false,
  });

  @override
  List<Object?> get props => [messages, currentLanguage, isTranslating];

  TranslationLoaded copyWith({
    List<MessageModel>? messages,
    String? currentLanguage,
    bool? isTranslating,
  }) {
    return TranslationLoaded(
      messages: messages ?? this.messages,
      currentLanguage: currentLanguage ?? this.currentLanguage,
      isTranslating: isTranslating ?? this.isTranslating,
    );
  }
}

/// Translating state (message being translated)
class TranslationInProgress extends TranslationState {
  final List<MessageModel> messages;
  final String currentLanguage;
  final String messageId;

  const TranslationInProgress({
    required this.messages,
    required this.currentLanguage,
    required this.messageId,
  });

  @override
  List<Object?> get props => [messages, currentLanguage, messageId];
}

/// Translation successful
class TranslationSuccess extends TranslationState {
  final List<MessageModel> messages;
  final String currentLanguage;
  final MessageModel userMessage;
  final MessageModel botMessage;

  const TranslationSuccess({
    required this.messages,
    required this.currentLanguage,
    required this.userMessage,
    required this.botMessage,
  });

  @override
  List<Object?> get props => [
    messages,
    currentLanguage,
    userMessage,
    botMessage,
  ];
}

/// Translation failed
class TranslationError extends TranslationState {
  final List<MessageModel> messages;
  final String currentLanguage;
  final String error;
  final String? failedMessageId;

  const TranslationError({
    required this.messages,
    required this.currentLanguage,
    required this.error,
    this.failedMessageId,
  });

  @override
  List<Object?> get props => [
    messages,
    currentLanguage,
    error,
    failedMessageId,
  ];
}

/// Voice recording state
class TranslationRecording extends TranslationState {
  final List<MessageModel> messages;
  final String currentLanguage;
  final Duration recordingDuration;

  const TranslationRecording({
    required this.messages,
    required this.currentLanguage,
    required this.recordingDuration,
  });

  @override
  List<Object?> get props => [messages, currentLanguage, recordingDuration];
}

/// Language switched
class TranslationLanguageSwitched extends TranslationState {
  final List<MessageModel> messages;
  final String newLanguage;

  const TranslationLanguageSwitched({
    required this.messages,
    required this.newLanguage,
  });

  @override
  List<Object?> get props => [messages, newLanguage];
}

/// Message deleted
class TranslationMessageDeleted extends TranslationState {
  final List<MessageModel> messages;
  final String currentLanguage;
  final String deletedMessageId;

  const TranslationMessageDeleted({
    required this.messages,
    required this.currentLanguage,
    required this.deletedMessageId,
  });

  @override
  List<Object?> get props => [messages, currentLanguage, deletedMessageId];
}

/// All messages cleared
class TranslationCleared extends TranslationState {
  final String currentLanguage;

  const TranslationCleared({required this.currentLanguage});

  @override
  List<Object?> get props => [currentLanguage];
}
