import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_localizations/syncfusion_localizations.dart';

// Providers
import 'package:work_space_hub/providers/app_providers.dart';
import 'package:work_space_hub/providers/language_provider.dart';
import 'core/controllers/theme_provider.dart';
import 'core/theme/app_theme.dart';

// Storage
import 'package:work_space_hub/storage_local/shared_preferences_controller.dart';

// Screens & Widgets
import 'package:work_space_hub/screens/launch_screen.dart';
import 'package:work_space_hub/screens/out_boarding_screen.dart';
import 'package:work_space_hub/screens/login_register_tab_bar.dart';
import 'package:work_space_hub/screens/bottom_nav_screen.dart';
import 'package:work_space_hub/screens/register_completed.dart';
import 'package:work_space_hub/widgets/booking/book_space_payment_completed.dart'; // الصفحة المعتمدة
import 'package:work_space_hub/screens/event_payment_completed.dart';
import 'package:work_space_hub/screens/change_completed.dart';
import 'package:work_space_hub/screens/change_password.dart';
import 'package:work_space_hub/widgets/settings/settings_favorite.dart';
import 'package:work_space_hub/widgets/settings/settings_personal_information.dart';
import 'package:work_space_hub/widgets/settings/settings_settings.dart';
import 'package:work_space_hub/widgets/booking/card_booking_history.dart';
import 'package:work_space_hub/widgets/booking/card_booking_on_going.dart';
import 'package:work_space_hub/widgets/booking/card_booking_pending.dart';
// تم حذف import 'package:work_space_hub/widgets/booking/stripe_payment.dart';

import 'models/order.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SharedPrefController().initPreferences();

  try {
    Stripe.publishableKey =
        "pk_test_51TCEl1RklmGXyhLmnxYFeFyxgUxPnO1sEOE6UdHlGJtY08krelSM73QfKhaji3VyceDqaVqjpKnZrOhCrbPsyaX500rc7o2z46";
    await Stripe.instance.applySettings();
  } catch (e) {
    debugPrint("Stripe Initialization Error: $e");
  }

  runApp(
    MultiProvider(providers: AppProviders.providers, child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WorkSpace Hub',
      locale: languageProvider.locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        SfGlobalLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      initialRoute: '/launch_screen',

      routes: {
        '/launch_screen': (context) => const SplashScreen(),
        '/out_boarding_screen': (context) => const OutBoardingScreen(),
        '/login_register_screen': (context) => const LoginRegisterScreen(),
        '/bottom_nav_screen': (context) => const BottomNavScreen(),
        '/register_completed': (context) => const RegisterCompleted(),
        '/change_completed': (context) => const ChangeCompleted(),
        '/personal_information_screen': (context) =>
            const SettingsPersonalInformation(),
        '/favorite_screen': (context) => const SettingsFavorite(),
        '/settings_screen': (context) => const MainSettings(),
        '/change_password': (context) => const ChangePassword(),
        '/book_space_Payment_Completed': (context) =>
            const BookSpacePaymentCompleted(),
        '/event_payment_completed': (context) => const EventPaymentCompleted(),
        '/my_bookings': (context) => const BottomNavScreen(),
      },

      onGenerateRoute: (settings) {
        if (settings.name == '/card_booking_pending') {
          final args = settings.arguments;
          if (args is Order) {
            return MaterialPageRoute(
              builder: (context) => CardBookingPending(order: args),
            );
          }
          return MaterialPageRoute(
            builder: (context) => const BottomNavScreen(),
          );
        }

        if (settings.name == '/card_booking_on_going') {
          final args = settings.arguments;
          if (args is Order) {
            return MaterialPageRoute(
              builder: (context) => CardBookingOnGoing(order: args),
            );
          }
          return MaterialPageRoute(
            builder: (context) => const BottomNavScreen(),
          );
        }

        if (settings.name == '/card_booking_history') {
          final args = settings.arguments;
          if (args is Order) {
            return MaterialPageRoute(
              builder: (context) => CardBookingHistory(order: args),
            );
          }
          return MaterialPageRoute(
            builder: (context) => const BottomNavScreen(),
          );
        }

        return null;
      },
    );
  }
}
