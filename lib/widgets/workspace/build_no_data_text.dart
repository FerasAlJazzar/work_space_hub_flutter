import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../../core/theme/app_theme.dart';

Widget buildNoDataText({
  required BuildContext context,
  String? message,
  IconData icon = Icons.inbox_rounded,
}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final isAr = Localizations.localeOf(context).languageCode == 'ar';

  return Center(
    child: SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 80,
              color: theme.hintColor.withValues(alpha: isDark ? 0.2 : 0.4),
            ),

            const SizedBox(height: 16),

            Text(
              message ?? context.tr('no_data_available'),
              textAlign: TextAlign.center,
              style: theme.textTheme.displayLarge?.copyWith(
                fontSize: 18,
                fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
                color: isDark
                    ? Colors.white70
                    : AppTheme.secondaryColor.withValues(alpha: 0.6),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              context.tr('check_later_hint'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
                color: theme.hintColor.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}