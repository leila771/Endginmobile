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

  // Stream subscription for watching messages
  StreamSubscription<List<MessageModel>>? _messagesSubscription;

  TranslationCubit({
    required LocalDatabaseRepository localRepository,
    required TranslationApiRepository apiRepository,
  }) : _localRepository = localRepository,
       _apiRepository = apiRepository,
       super(const TranslationInitial());

  /// Initialize the cubit and start watching messages
  Future<void> initialize() async {
    emit(const TranslationLoadingHistory());

    try {
      await _localRepository.initialize();

      // Start watching messages in real-time
      _messagesSubscription = _localRepository.watchMessages().listen(
        (messages) {
          _messages = messages;

          // Only emit loaded state if not currently in special states
          if (state is! TranslationInProgress &&
              state is! TranslationRecording) {
            emit(
              TranslationLoaded(
                messages: List.from(_messages),
                currentLanguage: _currentLanguage,
              ),
            );
          }
        },
        onError: (error) {
          emit(
            TranslationError(
              messages: _messages,
              currentLanguage: _currentLanguage,
              error: 'Failed to watch messages: ${error.toString()}',
            ),
          );
        },
      );

      // Initial load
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

  /// Load messages from local database (initial load only)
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

    // Emit translating state
    emit(
      TranslationInProgress(
        messages: List.from(_messages),
        currentLanguage: _currentLanguage,
        messageId: userMessage.messageId,
      ),
    );

    // Save user message to database (watcher will update UI automatically)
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

        // Save both messages (watcher will update UI)
        await _localRepository.saveMessage(updatedUserMessage);
        await _localRepository.saveMessage(botMessage);

        // Emit success state briefly
        emit(
          TranslationSuccess(
            messages: List.from(_messages),
            currentLanguage: _currentLanguage,
            userMessage: updatedUserMessage,
            botMessage: botMessage,
          ),
        );

        // Return to loaded state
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

        final updatedMessage = message.copyWith(
          status: AppConstants.messageStatusSent,
          translatedText: translatedText,
          errorMessage: null,
        );

        final botMessage = MessageModel.botMessage(
          originalText: message.text,
          translatedText: translatedText,
          sourceLanguage: message.sourceLanguage,
          targetLanguage: message.targetLanguage,
          userMessageId: message.messageId,
        );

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
          message,
          result['error'] as String? ?? AppConstants.errorTranslation,
        );
      }
    } catch (e) {
      await _handleTranslationError(message, AppConstants.errorNetwork);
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
      // Watcher will automatically update _messages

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
      // Watcher will automatically update _messages to empty list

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
    _messagesSubscription?.cancel();
    _localRepository.dispose();
    return super.close();
  }
}
