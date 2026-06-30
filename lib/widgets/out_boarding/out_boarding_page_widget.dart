import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class OutBoardingPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final String image;

  const OutBoardingPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          flex: 3,
          child: Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(30)),
            child: Image.asset(image, fit: BoxFit.contain),
          ),
        ),

        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 26,
                    fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
                    color: isDark ? Colors.white : AppTheme.secondaryColor,
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: theme.hintColor.withValues(alpha: 0.7),
                    fontSize: 16,
                    fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
