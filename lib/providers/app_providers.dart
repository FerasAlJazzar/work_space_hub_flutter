import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import '../core/controllers/theme_provider.dart';
import 'language_provider.dart';

class AppProviders {
  static List<SingleChildWidget> providers = [
    ChangeNotifierProvider(create: (_) => ThemeProvider()),
    ChangeNotifierProvider(create: (_) => LanguageProvider()),
  ];
}