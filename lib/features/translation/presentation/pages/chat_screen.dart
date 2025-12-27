import 'package:endgin/core/utils/message_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../business_logic/cubit/translation_cubit.dart';
import '../../data/models/message_model.dart';
import '../../../../core/utils/date_formatter.dart';
import '../widgets/chat_app_bar.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/voice_recording_sheet.dart';
import '../widgets/error_toast.dart';
import '../widgets/date_separator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();
  bool _showErrorToast = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    // Initialize cubit
    context.read<TranslationCubit>().initialize();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  void _handleSendMessage() {
    final text = _textController.text.trim();
    if (text.isNotEmpty) {
      context.read<TranslationCubit>().sendMessage(text);
      _textController.clear();
      _scrollToBottom();
    }
  }

  void _handleVoiceRecording() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const VoiceRecordingSheet(),
    );
  }

  void _showError(String message) {
    setState(() {
      _showErrorToast = true;
      _errorMessage = message;
    });

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showErrorToast = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            BlocBuilder<TranslationCubit, TranslationState>(
              builder: (context, state) {
                String currentLanguage = 'en';
                if (state is TranslationLoaded) {
                  currentLanguage = state.currentLanguage;
                } else if (state is TranslationInProgress) {
                  currentLanguage = state.currentLanguage;
                } else if (state is TranslationError) {
                  currentLanguage = state.currentLanguage;
                } else if (state is TranslationRecording) {
                  currentLanguage = state.currentLanguage;
                }

                return ChatAppBar(
                  currentLanguage: currentLanguage,
                  onLanguageSwitch: () {
                    context.read<TranslationCubit>().switchLanguage();
                  },
                  onHistoryTap: () {
                    // Navigate to history or show menu
                  },
                );
              },
            ),

            // Messages List
            Expanded(
              child: BlocConsumer<TranslationCubit, TranslationState>(
                listener: (context, state) {
                  if (state is TranslationSuccess) {
                    _scrollToBottom();
                  } else if (state is TranslationError) {
                    _showError(state.error);
                  }
                },
                builder: (context, state) {
                  if (state is TranslationLoadingHistory) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  List<MessageModel> messages = [];
                  bool isTranslating = false;

                  if (state is TranslationLoaded) {
                    messages = state.messages;
                    isTranslating = state.isTranslating;
                  } else if (state is TranslationInProgress) {
                    messages = state.messages;
                    isTranslating = true;
                  } else if (state is TranslationSuccess) {
                    messages = state.messages;
                  } else if (state is TranslationError) {
                    messages = state.messages;
                  } else if (state is TranslationRecording) {
                    messages = state.messages;
                  }

                  if (messages.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.translate,
                            size: 64,
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No messages yet',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface.withOpacity(0.5),
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Start a conversation to translate',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface.withOpacity(0.4),
                                ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: messages.length + (isTranslating ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Show typing indicator at the end if translating
                      if (isTranslating && index == messages.length) {
                        return const Padding(
                          padding: EdgeInsets.only(top: 8.0, bottom: 8.0),
                          child: TypingIndicator(),
                        );
                      }

                      final message = messages[index];
                      final previousMessage = index > 0
                          ? messages[index - 1]
                          : null;

                      final showDateSeparator =
                          MessageUtils.shouldShowDateSeparator(
                            previousMessage?.timestamp,
                            message.timestamp,
                          );

                      return Column(
                        children: [
                          if (showDateSeparator) ...[
                            DateSeparator(
                              date: DateFormatter.formatDateSeparator(
                                message.timestamp,
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          MessageBubble(
                            message: message,
                            onRetry: (messageId) {
                              context.read<TranslationCubit>().retryMessage(
                                messageId,
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            // Error Toast
            if (_showErrorToast)
              Positioned(
                bottom: 100,
                left: 16,
                right: 16,
                child: ErrorToast(
                  message: _errorMessage,
                  onRetry: () {
                    setState(() {
                      _showErrorToast = false;
                    });
                  },
                ),
              ),

            // Message Input
            BlocBuilder<TranslationCubit, TranslationState>(
              builder: (context, state) {
                String currentLanguage = 'en';
                if (state is TranslationLoaded) {
                  currentLanguage = state.currentLanguage;
                } else if (state is TranslationInProgress) {
                  currentLanguage = state.currentLanguage;
                } else if (state is TranslationError) {
                  currentLanguage = state.currentLanguage;
                }

                return MessageInput(
                  controller: _textController,
                  currentLanguage: currentLanguage,
                  onSend: _handleSendMessage,
                  onVoiceRecord: _handleVoiceRecording,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
