import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';

// ✅ التعديل: استيراد ملف الـ order فقط وحذف الاستيرادات المتعارضة لـ Room و Desk
import '../../models/order.dart';
import '../../models/meeting_room.dart';

class EventPaymentCompleted extends StatelessWidget {
  const EventPaymentCompleted({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    // استقبال الـ Order من الـ Arguments
    final Order? order = ModalRoute.of(context)?.settings.arguments as Order?;

    final String roomName = _getItemName(order, context);
    final String amount = order?.price.toString() ?? '0';
    final String date = _formatDate(order?.startDate);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              // أيقونة النجاح
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 80,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 40),
              Text(
                context.tr('event_success_title') ??
                    (isArabic ? "تم الدفع بنجاح!" : "Payment Success!"),
                style: theme.textTheme.displayLarge?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                context.tr('event_success_desc') ??
                    (isArabic
                        ? "تم تأكيد حجزك بنجاح، يمكنك العثور عليه في حجوزاتي."
                        : "Your booking has been confirmed."),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  height: 1.6,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 30),

              // كرت تفاصيل الفاتورة المختصرة
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: theme.dividerColor.withOpacity(0.1),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildRow(isArabic ? "المكان:" : "Space:", roomName, theme),
                    const Divider(height: 25),
                    _buildRow(
                      isArabic ? "المبلغ:" : "Amount:",
                      "$amount ₪",
                      theme,
                      isPrice: true,
                    ),
                    const Divider(height: 25),
                    _buildRow(isArabic ? "التاريخ:" : "Date:", date, theme),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // الأزرار الرئيسية
              _buildMainButton(context, theme),
              const SizedBox(height: 20),

              TextButton(
                onPressed: () {
                  // الانتقال لصفحة الحجوزات (غالباً التاب رقم 1 في الـ BottomNav)
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/bottom_nav_screen',
                    (route) => false,
                    arguments: 1,
                  );
                },
                child: Text(
                  context.tr('view_pass') ??
                      (isArabic ? "عرض الحجوزات" : "View Bookings"),
                  style: TextStyle(
                    color: theme.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // --- دوال المساعدة المصححة لتعمل مع الموديل الموحد ---

  String _getItemName(Order? order, BuildContext context) {
    if (order == null || order.item == null) return context.tr('workspace');

    final item = order.item;
    if (item is Room) return item.name;
    if (item is Desk) return item.name;
    if (item is MeetingRoom) return item.name;

    if (item is Map) return item['name'] ?? context.tr('workspace');

    return order.itemType?.split('\\').last ?? context.tr('workspace');
  }

  String _formatDate(dynamic date) {
    if (date == null) return "--/--/----";
    String d = date.toString();
    return d.contains(' ') ? d.split(' ')[0] : d;
  }

  Widget _buildMainButton(BuildContext context, ThemeData theme) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: theme.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () => Navigator.pushNamedAndRemoveUntil(
          context,
          '/bottom_nav_screen',
          (route) => false,
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 58),
          elevation: 0,
          shape: const StadiumBorder(),
        ),
        child: Text(
          context.tr('go_home_btn') ?? "Go Home",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildRow(
    String label,
    String value,
    ThemeData theme, {
    bool isPrice = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: theme.hintColor, fontSize: 14)),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: isPrice
                ? theme.primaryColor
                : theme.textTheme.displayLarge?.color,
          ),
        ),
      ],
    );
  }
}
