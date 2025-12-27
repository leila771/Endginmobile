import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/constants.dart';

class ChatAppBar extends StatelessWidget {
  final String currentLanguage;
  final VoidCallback onLanguageSwitch;
  final VoidCallback onHistoryTap;

  const ChatAppBar({
    Key? key,
    required this.currentLanguage,
    required this.onLanguageSwitch,
    required this.onHistoryTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEnglish = currentLanguage == AppConstants.languageEnglish;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back button
          // IconButton(
          //   icon: const Icon(Icons.arrow_back),
          //   iconSize: 24,
          //   onPressed: () => Navigator.of(context).pop(),
          //   color: isDark ? Colors.white : AppColors.textPrimary,
          // ),

          // Language switcher
          Expanded(
            child: GestureDetector(
              onTap: onLanguageSwitch,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isEnglish ? 'English 🇺🇸' : 'Pidgin 🇳🇬',
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.sync_alt,
                        size: 18,
                        color: isDark ? Colors.white54 : AppColors.textGray,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isEnglish ? 'Pidgin 🇳🇬' : 'English 🇺🇸',
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tap to switch',
                    style: AppTextStyles.captionSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // History button
          IconButton(
            icon: const Icon(Icons.history),
            iconSize: 24,
            onPressed: onHistoryTap,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ],
      ),
    );
  }
}
