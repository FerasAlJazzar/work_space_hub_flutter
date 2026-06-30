import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../models/bn_item.dart';
import '../widgets/home/btn_home_page.dart';
import '../widgets/home/btn_main_page.dart';
import '../widgets/notification/notification_inbox.dart';
import 'booking_tab_bar.dart';
import 'package:work_space_hub/screens/settings_screen.dart';

class BottomNavScreen extends StatefulWidget {
  const BottomNavScreen({super.key});

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  int _currentIndex = 2;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is int) {
      setState(() {
        _currentIndex = args;
      });
    }
  }

  List<BnItem> get _items => <BnItem>[
    BnItem(context.tr('explore'), const HomeScreen()),
    // Index 0
    BnItem(context.tr('booking'), const BookingScreen()),
    // Index 1
    BnItem(context.tr('home'), const MainPage()),
    // Index 2
    BnItem(context.tr('notifications'), const SettingsInbox()),
    // Index 3
    BnItem(context.tr('settings'), const SettingsScreen()),
    // Index 4
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: false,
      backgroundColor: theme.scaffoldBackgroundColor,
      body: _items[_currentIndex].widget,

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        margin: const EdgeInsets.only(top: 10),
        height: 64,
        width: 64,
        decoration: BoxDecoration(
          color: theme.primaryColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: theme.primaryColor.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(color: theme.scaffoldBackgroundColor, width: 4),
        ),
        child: InkWell(
          onTap: () => setState(() => _currentIndex = 2),
          customBorder: const CircleBorder(),
          child: Icon(
            _currentIndex == 2
                ? Icons.grid_view_rounded
                : Icons.grid_view_outlined,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: theme.cardColor,
        elevation: 15,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomItem(
                context,
                0,
                Icons.compass_calibration_outlined,
                Icons.compass_calibration_rounded,
              ),
              _buildBottomItem(
                context,
                1,
                Icons.confirmation_number_outlined,
                Icons.confirmation_number_rounded,
              ), // زر الحجوزات
              const SizedBox(width: 48),
              _buildBottomItem(
                context,
                3,
                Icons.notifications_none_rounded,
                Icons.notifications_active_rounded,
              ),
              _buildBottomItem(
                context,
                4,
                Icons.tune_rounded,
                Icons.tune_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomItem(
    BuildContext context,
    int index,
    IconData inactiveIcon,
    IconData activeIcon,
  ) {
    final theme = Theme.of(context);
    bool isSelected = _currentIndex == index;

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.primaryColor.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          isSelected ? activeIcon : inactiveIcon,
          size: 26,
          color: isSelected ? theme.primaryColor : theme.hintColor,
        ),
      ),
    );
  }
}
