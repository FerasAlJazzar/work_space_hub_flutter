import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import 'booking_page_widget.dart';

class BookingPending extends StatefulWidget {
  const BookingPending({super.key});

  @override
  State<BookingPending> createState() => _BookingPendingState();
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

class _BookingPendingState extends State<BookingPending> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.cardColor,
        centerTitle: true,
        leading: null,
        automaticallyImplyLeading: false,

        title: Text(
          context.tr('pending_reservation_title'),
          style: theme.textTheme.displayLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Divider(
            height: 1,
            color: theme.dividerColor.withValues(alpha: 0.1),
          ),
        ),
      ),
      body: ScrollConfiguration(
        behavior: _NoGlowScrollBehavior(),
        child: const BookingPageWidget(status: 'pending'),
      ),
    );
  }
}
