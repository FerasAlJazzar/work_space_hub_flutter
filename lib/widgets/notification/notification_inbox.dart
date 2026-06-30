import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../../core/theme/app_theme.dart';

class SettingsInbox extends StatefulWidget {
  const SettingsInbox({super.key});

  @override
  State<SettingsInbox> createState() => _SettingsInboxState();
}

class _SettingsInboxState extends State<SettingsInbox> {
  bool hasNotifications = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        // تم حذف الـ leading (السهم) من هنا نهائياً
        automaticallyImplyLeading: false,
        // لضمان عدم ظهور سهم افتراضي من النظام
        centerTitle: true,
        title: Text(
          context.tr('notifications_title'),
          style: TextStyle(
            color: isDark ? Colors.white : AppTheme.secondaryColor,
            fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          if (hasNotifications)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextButton(
                onPressed: () {
                  setState(() {
                    // منطق مسح الكل
                  });
                },
                child: Text(
                  context.tr('clear_all_btn'),
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
                    fontSize: 14,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _buildNotificationList(context, isDark, isArabic),
    );
  }

  Widget _buildNotificationList(
    BuildContext context,
    bool isDark,
    bool isArabic,
  ) {
    final theme = Theme.of(context);

    return ListView.builder(
      // الحفاظ على الإزاحة السفلية (120) لضمان عدم التداخل مع القائمة السفلية
      padding: const EdgeInsets.only(left: 12, right: 12, top: 10, bottom: 120),
      physics: const BouncingScrollPhysics(),
      itemCount: 15,
      cacheExtent: 250,
      itemBuilder: (context, index) {
        bool isUnread = index < 2;
        return RepaintBoundary(
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
              border: isUnread
                  ? Border(
                      left: isArabic
                          ? BorderSide.none
                          : const BorderSide(
                              color: AppTheme.primaryColor,
                              width: 4,
                            ),
                      right: isArabic
                          ? const BorderSide(
                              color: AppTheme.primaryColor,
                              width: 4,
                            )
                          : BorderSide.none,
                    )
                  : null,
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              leading: _buildLeadingIcon(),
              title: _buildTitleRow(context, index, isDark, isArabic, isUnread),
              subtitle: _buildSubtitle(context, isArabic),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLeadingIcon() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.08),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.notifications_active_outlined,
        color: AppTheme.primaryColor,
        size: 20,
      ),
    );
  }

  Widget _buildTitleRow(
    BuildContext context,
    int index,
    bool isDark,
    bool isArabic,
    bool isUnread,
  ) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            context.tr('booking_declined_title'),
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isDark ? Colors.white : AppTheme.secondaryColor,
              fontWeight: isUnread ? FontWeight.w900 : FontWeight.bold,
              fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          '${index + 1} ${context.tr('days_ago')}',
          style: TextStyle(
            fontSize: 10,
            fontFamily: isArabic ? 'tajawal' : null,
            color: theme.hintColor.withOpacity(0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildSubtitle(BuildContext context, bool isArabic) {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: Text(
        context.tr('booking_declined_desc'),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          fontFamily: isArabic ? 'tajawal' : null,
          color: Colors.grey,
          height: 1.3,
        ),
      ),
    );
  }
}
