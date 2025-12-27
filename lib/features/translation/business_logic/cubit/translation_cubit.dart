import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:endgin/core/constants/constants.dart';
import 'package:endgin/features/translation/data/models/message_model.dart';
import 'package:endgin/features/translation/data/repositories/local/local_database_repository.dart';
import 'package:endgin/features/translation/data/repositories/local/remote/translation_api_repository.dart';
import 'package:equatable/equatable.dart';

part 'translation_state.dart';

class TranslationCubit extends Cubit<TranslationState> {
  final LocalDatabaseRepository _localRepository;
  final TranslationApiRepository _apiRepository;

  String _currentLanguage = AppConstants.languageEnglish;
  List<MessageModel> _messages = [];

  // Voice recording timer
  Timer? _recordingTimer;
  Duration _recordingDuration = Duration.zero;

  TranslationCubit({
    required LocalDatabaseRepository localRepository,
    required TranslationApiRepository apiRepository,
  }) : _localRepository = localRepository,
       _apiRepository = apiRepository,
       super(const TranslationInitial());

  /// Initialize the cubit and load messages from database
  Future<void> initialize() async {
    emit(const TranslationLoadingHistory());

    try {
      await _localRepository.initialize();
      await loadMessages();
    } catch (e) {
      emit(
        TranslationError(
          messages: _messages,
          currentLanguage: _currentLanguage,
          error: 'Failed to initialize: ${e.toString()}',
        ),
      );
    }
  }

  /// Load messages from local database
  Future<void> loadMessages() async {
    try {
      _messages = await _localRepository.getAllMessages();

      emit(
        TranslationLoaded(
          messages: List.from(_messages),
          currentLanguage: _currentLanguage,
        ),
      );
    } catch (e) {
      emit(
        TranslationError(
          messages: _messages,
          currentLanguage: _currentLanguage,
          error: 'Failed to load messages: ${e.toString()}',
        ),
      );
    }
  }

  /// Send a text message and translate it
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final sourceLanguage = _currentLanguage;
    final targetLanguage = _currentLanguage == AppConstants.languageEnglish
        ? AppConstants.languagePidgin
        : AppConstants.languageEnglish;

    // Create user message
    final userMessage = MessageModel.userMessage(
      text: text.trim(),
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );

    // Add to local list and emit
    _messages.add(userMessage);

    emit(
      TranslationInProgress(
        messages: List.from(_messages),
        currentLanguage: _currentLanguage,
        messageId: userMessage.messageId,
      ),
    );

    // Save user message to database
    try {
      await _localRepository.saveMessage(userMessage);
    } catch (e) {
      print('Error saving user message: $e');
    }

    // Call translation API
    try {
      final result = await _apiRepository.translateText(
        text: text.trim(),
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );

      if (result['success'] == true) {
        // Translation successful
        final translatedText = result['translatedText'] as String;

        // Update user message status
        final updatedUserMessage = userMessage.copyWith(
          status: AppConstants.messageStatusSent,
          translatedText: translatedText,
        );

        // Create bot message
        final botMessage = MessageModel.botMessage(
          originalText: text.trim(),
          translatedText: translatedText,
          sourceLanguage: sourceLanguage,
          targetLanguage: targetLanguage,
          userMessageId: userMessage.messageId,
        );

        // Update local messages list
        final userIndex = _messages.indexWhere(
          (m) => m.messageId == userMessage.messageId,
        );
        if (userIndex != -1) {
          _messages[userIndex] = updatedUserMessage;
        }
        _messages.add(botMessage);

        // Save to database
        await _localRepository.saveMessage(updatedUserMessage);
        await _localRepository.saveMessage(botMessage);

        emit(
          TranslationSuccess(
            messages: List.from(_messages),
            currentLanguage: _currentLanguage,
            userMessage: updatedUserMessage,
            botMessage: botMessage,
          ),
        );

        // Emit loaded state after success
        await Future.delayed(const Duration(milliseconds: 100));
        emit(
          TranslationLoaded(
            messages: List.from(_messages),
            currentLanguage: _currentLanguage,
          ),
        );
      } else {
        // Translation failed
        final errorMessage =
            result['error'] as String? ?? AppConstants.errorTranslation;

        await _handleTranslationError(userMessage, errorMessage);
      }
    } catch (e) {
      await _handleTranslationError(userMessage, AppConstants.errorNetwork);
    }
  }

  /// Handle translation error
  Future<void> _handleTranslationError(
    MessageModel userMessage,
    String errorMessage,
  ) async {
    final failedMessage = userMessage.copyWith(
      status: AppConstants.messageStatusFailed,
      errorMessage: errorMessage,
    );

    final userIndex = _messages.indexWhere(
      (m) => m.messageId == userMessage.messageId,
    );
    if (userIndex != -1) {
      _messages[userIndex] = failedMessage;
    }

    await _localRepository.updateMessageError(
      userMessage.messageId,
      errorMessage,
    );

    emit(
      TranslationError(
        messages: List.from(_messages),
        currentLanguage: _currentLanguage,
        error: errorMessage,
        failedMessageId: userMessage.messageId,
      ),
    );
  }

  /// Retry failed message
  Future<void> retryMessage(String messageId) async {
    final message = _messages.firstWhere(
      (m) => m.messageId == messageId,
      orElse: () => throw Exception('Message not found'),
    );

    if (message.status != AppConstants.messageStatusFailed) {
      return;
    }

    // Update message status to sending
    final retryMessage = message.copyWith(
      status: AppConstants.messageStatusSending,
      errorMessage: null,
    );

    final messageIndex = _messages.indexWhere((m) => m.messageId == messageId);
    if (messageIndex != -1) {
      _messages[messageIndex] = retryMessage;
    }

    emit(
      TranslationInProgress(
        messages: List.from(_messages),
        currentLanguage: _currentLanguage,
        messageId: messageId,
      ),
    );

    await _localRepository.updateMessageStatus(
      messageId,
      AppConstants.messageStatusSending,
    );

    // Retry translation
    try {
      final result = await _apiRepository.translateText(
        text: message.text,
        sourceLanguage: message.sourceLanguage,
        targetLanguage: message.targetLanguage,
      );

      if (result['success'] == true) {
        final translatedText = result['translatedText'] as String;

        final updatedMessage = retryMessage.copyWith(
          status: AppConstants.messageStatusSent,
          translatedText: translatedText,
        );

        final botMessage = MessageModel.botMessage(
          originalText: message.text,
          translatedText: translatedText,
          sourceLanguage: message.sourceLanguage,
          targetLanguage: message.targetLanguage,
          userMessageId: message.messageId,
        );

        if (messageIndex != -1) {
          _messages[messageIndex] = updatedMessage;
        }
        _messages.add(botMessage);

        await _localRepository.saveMessage(updatedMessage);
        await _localRepository.saveMessage(botMessage);

        emit(
          TranslationSuccess(
            messages: List.from(_messages),
            currentLanguage: _currentLanguage,
            userMessage: updatedMessage,
            botMessage: botMessage,
          ),
        );

        await Future.delayed(const Duration(milliseconds: 100));
        emit(
          TranslationLoaded(
            messages: List.from(_messages),
            currentLanguage: _currentLanguage,
          ),
        );
      } else {
        await _handleTranslationError(
          retryMessage,
          result['error'] as String? ?? AppConstants.errorTranslation,
        );
      }
    } catch (e) {
      await _handleTranslationError(retryMessage, AppConstants.errorNetwork);
    }
  }

  /// Switch language (English <-> Pidgin)
  void switchLanguage() {
    _currentLanguage = _currentLanguage == AppConstants.languageEnglish
        ? AppConstants.languagePidgin
        : AppConstants.languageEnglish;

    emit(
      TranslationLanguageSwitched(
        messages: List.from(_messages),
        newLanguage: _currentLanguage,
      ),
    );

    // Return to loaded state
    Future.delayed(const Duration(milliseconds: 100), () {
      emit(
        TranslationLoaded(
          messages: List.from(_messages),
          currentLanguage: _currentLanguage,
        ),
      );
    });
  }

  /// Start voice recording
  void startRecording() {
    _recordingDuration = Duration.zero;

    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _recordingDuration += const Duration(seconds: 1);

      emit(
        TranslationRecording(
          messages: List.from(_messages),
          currentLanguage: _currentLanguage,
          recordingDuration: _recordingDuration,
        ),
      );
    });

    emit(
      TranslationRecording(
        messages: List.from(_messages),
        currentLanguage: _currentLanguage,
        recordingDuration: _recordingDuration,
      ),
    );
  }

  /// Stop voice recording and send
  Future<void> stopRecording({String? transcribedText}) async {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _recordingDuration = Duration.zero;

    // Return to loaded state
    emit(
      TranslationLoaded(
        messages: List.from(_messages),
        currentLanguage: _currentLanguage,
      ),
    );

    // If we have transcribed text, send it
    if (transcribedText != null && transcribedText.trim().isNotEmpty) {
      await sendMessage(transcribedText);
    }
  }

  /// Cancel voice recording
  void cancelRecording() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _recordingDuration = Duration.zero;

    emit(
      TranslationLoaded(
        messages: List.from(_messages),
        currentLanguage: _currentLanguage,
      ),
    );
  }

  /// Delete a message
  Future<void> deleteMessage(String messageId) async {
    try {
      await _localRepository.deleteMessage(messageId);
      _messages.removeWhere((m) => m.messageId == messageId);

      emit(
        TranslationMessageDeleted(
          messages: List.from(_messages),
          currentLanguage: _currentLanguage,
          deletedMessageId: messageId,
        ),
      );

      await Future.delayed(const Duration(milliseconds: 100));
      emit(
        TranslationLoaded(
          messages: List.from(_messages),
          currentLanguage: _currentLanguage,
        ),
      );
    } catch (e) {
      emit(
        TranslationError(
          messages: _messages,
          currentLanguage: _currentLanguage,
          error: 'Failed to delete message: ${e.toString()}',
        ),
      );
    }
  }

  /// Clear all messages
  Future<void> clearAllMessages() async {
    try {
      await _localRepository.clearAllMessages();
      _messages.clear();

      emit(TranslationCleared(currentLanguage: _currentLanguage));

      await Future.delayed(const Duration(milliseconds: 100));
      emit(
        TranslationLoaded(
          messages: List.from(_messages),
          currentLanguage: _currentLanguage,
        ),
      );
    } catch (e) {
      emit(
        TranslationError(
          messages: _messages,
          currentLanguage: _currentLanguage,
          error: 'Failed to clear messages: ${e.toString()}',
        ),
      );
    }
  }

  /// Get current language
  String get currentLanguage => _currentLanguage;

  /// Get current messages
  List<MessageModel> get messages => List.from(_messages);

  @override
  Future<void> close() {
    _recordingTimer?.cancel();
    return super.close();
  }
}
