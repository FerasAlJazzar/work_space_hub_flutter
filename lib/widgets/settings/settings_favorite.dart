import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart'; // استيراد الـ Extension
import '../../core/theme/app_theme.dart';
import '../../screens/bottom_nav_screen.dart';

class SettingsFavorite extends StatelessWidget {
  const SettingsFavorite({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: isDark ? Colors.white : AppTheme.secondaryColor,
            size: 20,
          ),
        ),
        title: Text(
          context.tr('favorites_title'),
          style: TextStyle(fontFamily: isArabic ? 'tajawal' : 'avenir-heavy'),
        ),
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite_border_rounded,
                size: 80,
                color: AppTheme.primaryColor.withValues(alpha: 0.4),
              ),
            ),

            const SizedBox(height: 40),

            Text(
              context.tr('no_favorites_title'),
              style: theme.textTheme.displayLarge?.copyWith(
                fontSize: 22,
                fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
                color: isDark ? Colors.white : AppTheme.secondaryColor,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              context.tr('no_favorites_subtitle'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: theme.hintColor.withValues(alpha: 0.6),
                fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
                height: 1.5,
              ),
            ),

            const SizedBox(height: 50),

            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(
                      alpha: isDark ? 0.4 : 0.25,
                    ),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BottomNavScreen(),
                    ),
                        (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(shape: const StadiumBorder()),
                child: Text(
                  context.tr('explore_spaces_btn'),
                  style: TextStyle(
                    fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            Opacity(
              opacity: isDark ? 0.3 : 0.15,
              child: Image.asset(
                'images/logo.png',
                width: 80,
                color: isDark ? Colors.white : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}