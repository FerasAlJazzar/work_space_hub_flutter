import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:work_space_hub/api/api_controller.dart'; // تأكد من المسار
import 'package:work_space_hub/core/localization/app_languages.dart';
import 'package:work_space_hub/providers/language_provider.dart';
import '../../screens/bottom_nav_screen.dart';
import '../home/main_btn_widget.dart';
import 'email_pass_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _emailTextController;
  late TextEditingController _passwordTextController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailTextController = TextEditingController();
    _passwordTextController = TextEditingController();
  }

  @override
  void dispose() {
    _emailTextController.dispose();
    _passwordTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isAr = Provider.of<LanguageProvider>(context).isArabic;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 40.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                Text(
                  context.tr('welcome_back'),
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr('login_subtitle'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 16,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 48),

                EmailPasswordWidget(
                  controller: _emailTextController,
                  labelText: context.tr('email_address'),
                  prefixIcon: Icons.email_outlined,
                  textInputType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 20),

                EmailPasswordWidget(
                  controller: _passwordTextController,
                  labelText: context.tr('password'),
                  prefixIcon: Icons.lock_outline_rounded,
                  isPassword: true,
                  textInputType: TextInputType.visiblePassword,
                ),

                Align(
                  alignment: isAr
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/forgot_password'),
                    child: Text(
                      context.tr('forgot_password'),
                      style: TextStyle(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'avenir-heavy',
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                BasicMainButtonWidget(
                  label: context.tr('login_btn'),
                  isLoading: _isLoading,
                  callback: () => _performLogin(),
                ),

                const SizedBox(height: 30),

                _buildVisitorButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVisitorButton(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: TextButton(
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const BottomNavScreen()),
          );
        },
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        ),
        child: RichText(
          text: TextSpan(
            text: context.tr('no_account_text'),
            style: TextStyle(
              color: isDark ? Colors.grey[400] : Colors.grey[700],
              fontSize: 14,
              fontFamily: 'avenir-heavy',
            ),
            children: [
              TextSpan(
                text: context.tr('enter_visitor'),
                style: TextStyle(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _performLogin() {
    if (_checkData()) _login();
  }

  bool _checkData() {
    if (_emailTextController.text.isNotEmpty &&
        _passwordTextController.text.isNotEmpty) {
      return true;
    }
    _showSnackBar(context.tr('enter_credentials_error'), isError: true);
    return false;
  }

  void _showSnackBar(String message, {bool isError = false}) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : theme.primaryColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  void _login() async {
    setState(() => _isLoading = true);

    bool success = await ApiController().login(
      context,
      email: _emailTextController.text,
      password: _passwordTextController.text,
    );

    if (mounted) {
      setState(() => _isLoading = false);

      if (success) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/bottom_nav_screen',
          (route) => false,
        );
      }
    }
  }
}
