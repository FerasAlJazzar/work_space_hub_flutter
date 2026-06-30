import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_languages.dart';
import '../../core/theme/app_theme.dart';
import '../../core/controllers/theme_provider.dart';
import '../../providers/language_provider.dart';

class MainSettings extends StatelessWidget {
  const MainSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return const GlobalPreferencesPage();
  }
}

class GlobalPreferencesPage extends StatelessWidget {
  const GlobalPreferencesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final langProvider = Provider.of<LanguageProvider>(context);

    final theme = Theme.of(context);
    final bool isDark = themeProvider.themeMode == ThemeMode.dark;
    final bool isAr = langProvider.isArabic;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            isAr ? Icons.arrow_back_ios_new : Icons.arrow_back_ios_new,
            color: isDark ? Colors.white : AppTheme.secondaryColor,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.tr('settings'),
          style: TextStyle(fontFamily: isAr ? 'tajawal' : 'avenir-heavy'),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: theme.shadowColor.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildPreferenceItem(
                    context,
                    icon: Icons.language_rounded,
                    title: context.tr('language'),
                    subtitle: isAr ? 'العربية' : 'English',
                    isAr: isAr,
                    onTap: () =>
                        _showLanguageBottomSheet(context, langProvider),
                  ),
                  Divider(height: 1, indent: 55, color: theme.dividerColor),

                  _buildPreferenceItem(
                    context,
                    icon: Icons.payments_outlined,
                    title: context.tr('currency'),
                    subtitle: 'USD',
                    isAr: isAr,
                    onTap: () => _showBottomSheet(
                      context,
                      context.tr('select_currency'),
                      ['USD', 'ILS', 'EUR'],
                      isAr: isAr,
                    ),
                  ),
                  Divider(height: 1, indent: 55, color: theme.dividerColor),

                  _buildPreferenceItem(
                    context,
                    icon: Icons.palette_outlined,
                    title: context.tr('theme'),
                    subtitle: _getCurrentThemeName(context, themeProvider),
                    isAr: isAr,
                    onTap: () => _showThemeBottomSheet(context, themeProvider),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            _buildDeleteAccountTile(context, isDark, isAr),
          ],
        ),
      ),
    );
  }

  String _getCurrentThemeName(BuildContext context, ThemeProvider provider) {
    if (provider.themeMode == ThemeMode.system)
      return context.tr('system_default');
    if (provider.themeMode == ThemeMode.dark) return context.tr('dark_mode');
    return context.tr('light_mode');
  }

  Widget _buildPreferenceItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isAr,
  }) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppTheme.primaryColor, size: 22),
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: theme.hintColor.withValues(alpha: 0.6),
          fontSize: 13,
          fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
        ),
      ),
      trailing: Icon(
        isAr
            ? Icons.arrow_back_ios_new_rounded
            : Icons.arrow_forward_ios_rounded,
        size: 14,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  Widget _buildDeleteAccountTile(BuildContext context, bool isDark, bool isAr) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.red.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.delete_forever_outlined,
            color: Colors.redAccent,
            size: 22,
          ),
        ),
        title: Text(
          context.tr('delete_account'),
          style: TextStyle(
            color: Colors.redAccent,
            fontWeight: FontWeight.w600,
            fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
          ),
        ),
        trailing: Icon(
          isAr
              ? Icons.arrow_back_ios_new_rounded
              : Icons.arrow_forward_ios_rounded,
          size: 14,
          color: Colors.grey,
        ),
        onTap: () => _confirmDeleteAccount(context, isAr),
      ),
    );
  }

  void _showLanguageBottomSheet(
    BuildContext context,
    LanguageProvider langProvider,
  ) {
    _showBottomSheet(
      context,
      context.tr('select_lang'),
      [context.tr('english'), context.tr('arabic')],
      isAr: langProvider.isArabic,
      onSelect: (index) {
        String langCode = (index == 0) ? 'en' : 'ar';
        langProvider.setLanguage(langCode);
      },
      selectedIndex: langProvider.locale.languageCode == 'en' ? 0 : 1,
    );
  }

  void _showThemeBottomSheet(
    BuildContext context,
    ThemeProvider themeProvider,
  ) {
    final isAr = Provider.of<LanguageProvider>(context, listen: false).isArabic;
    _showBottomSheet(
      context,
      context.tr('select_theme'),
      [
        context.tr('system_default'),
        context.tr('light_mode'),
        context.tr('dark_mode'),
      ],
      isAr: isAr,
      onSelect: (index) {
        themeProvider.setTheme(ThemeMode.values[index]);
      },
      selectedIndex: themeProvider.themeMode.index,
    );
  }

  void _showBottomSheet(
    BuildContext context,
    String title,
    List<String> options, {
    void Function(int)? onSelect,
    int? selectedIndex,
    required bool isAr,
  }) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(25.0),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: theme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  title,
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 18,
                    fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
                  ),
                ),
              ),
              Divider(height: 1, color: theme.dividerColor),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: options.length,
                itemBuilder: (context, index) {
                  bool isSelected = selectedIndex == index;
                  return ListTile(
                    title: Text(
                      options[index],
                      style: TextStyle(
                        fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
                        color: isSelected
                            ? AppTheme.primaryColor
                            : theme.textTheme.bodyMedium?.color,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    trailing: Icon(
                      isSelected ? Icons.check_circle : Icons.circle_outlined,
                      size: 20,
                      color: isSelected
                          ? AppTheme.primaryColor
                          : theme.hintColor.withValues(alpha: 0.5),
                    ),
                    onTap: () {
                      if (onSelect != null) onSelect(index);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteAccount(BuildContext context, bool isAr) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            context.tr('sure_msg'),
            style: theme.textTheme.displayLarge?.copyWith(
              fontSize: 20,
              fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
            ),
          ),
          content: Text(
            context.tr('delete_msg'),
            style: TextStyle(
              fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
              color: theme.textTheme.bodyMedium?.color,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                context.tr('cancel'),
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: const StadiumBorder(),
              ),
              child: Text(
                context.tr('delete'),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
