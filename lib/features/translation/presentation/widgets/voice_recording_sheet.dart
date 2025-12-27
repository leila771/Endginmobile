import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../business_logic/cubit/translation_cubit.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import 'audio_wave_visualization.dart';

class VoiceRecordingSheet extends StatefulWidget {
  const VoiceRecordingSheet({Key? key}) : super(key: key);

  @override
  State<VoiceRecordingSheet> createState() => _VoiceRecordingSheetState();
}

class _VoiceRecordingSheetState extends State<VoiceRecordingSheet> {
  @override
  void initState() {
    super.initState();
    // Start recording when sheet opens
    context.read<TranslationCubit>().startRecording();
  }

  void _handleCancel() {
    context.read<TranslationCubit>().cancelRecording();
    Navigator.pop(context);
  }

  void _handleSend() {
    // TODO: Implement speech-to-text
    // For now, just stop recording
    context.read<TranslationCubit>().stopRecording();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF151C2B) : AppColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.4 : 0.06),
            blurRadius: 30,
            offset: const Offset(0, -8),
          ),
        ],
        border: Border(
          top: BorderSide(
            color: isDark
                ? AppColors.borderDark
                : Colors.white.withOpacity(0.5),
            width: 1,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 24),

          // Decorative glow
          Container(
            width: 128,
            height: 128,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
          ),

          // Audio visualization
          const SizedBox(height: 20),
          const AudioWaveVisualization(),

          const SizedBox(height: 20),

          // Status and Timer
          BlocBuilder<TranslationCubit, TranslationState>(
            builder: (context, state) {
              Duration duration = Duration.zero;
              if (state is TranslationRecording) {
                duration = state.recordingDuration;
              }

              return Column(
                children: [
                  Text(
                    'Enregistrement en cours...',
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: isDark
                          ? AppColors.primaryLight
                          : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormatter.formatDuration(duration),
                    style: AppTextStyles.recordingTimer.copyWith(
                      color: isDark
                          ? AppColors.textTertiary
                          : AppColors.textGray,
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 32),

          // Controls
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Cancel button
                _RecordingButton(
                  icon: Icons.close,
                  label: 'Annuler',
                  onTap: _handleCancel,
                  color: isDark ? AppColors.surfaceDark : Colors.grey[100]!,
                  iconColor: isDark ? AppColors.iconGray : Colors.grey[600]!,
                  hoverColor: isDark
                      ? Colors.red[900]!.withOpacity(0.2)
                      : Colors.red[50]!,
                  hoverIconColor: AppColors.error,
                ),

                // Mic button (pulsing)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Pulse animation
                    TweenAnimationBuilder(
                      tween: Tween<double>(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 1000),
                      builder: (context, double value, child) {
                        return Transform.scale(
                          scale: 1.0 + (value * 0.2),
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(
                                0.2 * (1 - value),
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                        );
                      },
                      onEnd: () {
                        setState(() {});
                      },
                    ),
                    // Main button
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.mic,
                        size: 36,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),

                // Send button
                _RecordingButton(
                  icon: Icons.send,
                  label: 'Envoyer',
                  onTap: _handleSend,
                  color: isDark ? AppColors.surfaceDark : Colors.grey[100]!,
                  iconColor: isDark ? AppColors.iconGray : Colors.grey[600]!,
                  hoverColor: AppColors.primary.withOpacity(0.1),
                  hoverIconColor: AppColors.primary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _RecordingButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;
  final Color hoverColor;
  final Color hoverIconColor;

  const _RecordingButton({
    Key? key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
    required this.iconColor,
    required this.hoverColor,
    required this.hoverIconColor,
  }) : super(key: key);

  @override
  State<_RecordingButton> createState() => _RecordingButtonState();
}

class _RecordingButtonState extends State<_RecordingButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isHovering = true),
      onTapUp: (_) {
        setState(() => _isHovering = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isHovering = false),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _isHovering ? widget.hoverColor : widget.color,
              shape: BoxShape.circle,
            ),
            child: Icon(
              widget.icon,
              color: _isHovering ? widget.hoverIconColor : widget.iconColor,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.label,
            style: AppTextStyles.captionSmall.copyWith(
              color: _isHovering
                  ? widget.hoverIconColor.withOpacity(0.7)
                  : AppColors.iconGray,
            ),
          ),
        ],
      ),
    );
  }
}
