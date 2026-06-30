import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../../models/order.dart';

class BookSpacePaymentCompleted extends StatelessWidget {
  final Order? order;

  const BookSpacePaymentCompleted({super.key, this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final Order? rootOrder =
        order ?? ModalRoute.of(context)?.settings.arguments as Order?;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              const Spacer(flex: 2),

              _buildSuccessVisual(context),

              const SizedBox(height: 40),

              Text(
                context.tr('payment_success_title') ?? "Payment Successful",
                textAlign: TextAlign.center,
                style: theme.textTheme.displayLarge?.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              // وصف النجاح
              Text(
                context.tr('payment_success_desc') ??
                    "Your booking has been placed successfully.",
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  height: 1.6,
                  color: theme.brightness == Brightness.dark
                      ? Colors.grey[400]
                      : Colors.grey[600],
                ),
              ),

              const Spacer(flex: 3),

              // زر العودة للرئيسية
              _buildHomeButton(context),

              const SizedBox(height: 16),

              // زر عرض الحجوزات (التعديل الجوهري هنا)
              TextButton(
                onPressed: () {
                  /* التعديل: نتوجه دائماً لصفحة الحجوزات العامة داخل الـ BottomNav.
                    هذا يضمن أن الـ BookingPageWidget ستقوم بقراءة البيانات من
                    الـ Shared Preferences وعرض الحجز "قيد المزامنة" حتى لو فشل السيرفر.
                  */
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/bottom_nav_screen',
                    (route) => false,
                    arguments:
                        1, // التبويب رقم 1 (غالباً هو صفحة الحجوزات My Bookings)
                  );
                },
                child: Text(
                  context.tr('view_my_booking') ?? "View My Bookings",
                  style: TextStyle(
                    color: theme.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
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

  // الودجت الخاصة بشكل أيقونة النجاح
  Widget _buildSuccessVisual(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          Icons.check_circle_rounded,
          size: 90,
          color: theme.primaryColor,
        ),
      ),
    );
  }

  // الودجت الخاصة بزر العودة للرئيسية
  Widget _buildHomeButton(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: theme.primaryColor.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          // العودة للرئيسية (التبويب رقم 0)
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/bottom_nav_screen',
            (route) => false,
            arguments: 0,
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 58),
          shape: const StadiumBorder(),
          elevation: 0,
        ),
        child: Text(
          context.tr('back_to_home') ?? "Back to Home",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
