import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../../core/theme/app_theme.dart';

class SettingListTileWidget extends StatelessWidget {
  final String destinationRoute;
  final String listTileName;
  final IconData leadingIcon;
  final Color? iconColor;
  final Future<void> Function()? onTap;

  const SettingListTileWidget({
    super.key,
    required this.destinationRoute,
    required this.listTileName,
    required this.leadingIcon,
    this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        onTap: () async {
          if (onTap != null) {
            await onTap!();
          } else {
            Navigator.pushNamed(context, destinationRoute);
          }
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (iconColor ?? AppTheme.primaryColor).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            leadingIcon,
            color: iconColor ?? AppTheme.primaryColor,
            size: 22,
          ),
        ),
        title: Text(
          listTileName,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
          ),
        ),
        trailing: Icon(
          isArabic ? Icons.arrow_back_ios_new_rounded : Icons.arrow_forward_ios_rounded,
          color: theme.hintColor.withValues(alpha: 0.3),
          size: 16,
        ),
      ),
    );
  }
}