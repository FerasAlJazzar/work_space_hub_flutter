import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import 'booking_page_widget.dart';

class BookingHistory extends StatefulWidget {
  const BookingHistory({super.key});

  @override
  State<BookingHistory> createState() => _BookingHistoryState();
}

class _NoGlowScrollBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class _BookingHistoryState extends State<BookingHistory> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.cardColor,
        centerTitle: true,

        // --- التعديل هنا ---
        // نحذف الـ IconButton ونضع null أو SizedBox لكي لا يظهر السهم ويسبب كراش
        leading: null,
        automaticallyImplyLeading: false,

        // لمنع فلاتر من وضع سهم تلقائي
        title: Text(
          context.tr('booking_history_title'),
          style: theme.textTheme.displayLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Divider(height: 1, color: theme.dividerColor.withAlpha(20)),
        ),
      ),
      body: ScrollConfiguration(
        behavior: _NoGlowScrollBehavior(),
        child: const BookingPageWidget(status: 'completed'),
      ),
    );
  }
}
