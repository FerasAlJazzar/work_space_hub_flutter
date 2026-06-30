import 'package:flutter/material.dart';
import 'package:work_space_hub/api/api_controller.dart'; // استيراد الـ Controller
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user.dart';
import '../../screens/bottom_nav_screen.dart';
import '../home/main_btn_widget.dart';
import 'email_pass_widget.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late TextEditingController _emailTextController;
  late TextEditingController _userTextController;
  late TextEditingController _passwordTextController;
  late TextEditingController _confirmPasswordTextController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailTextController = TextEditingController();
    _passwordTextController = TextEditingController();
    _confirmPasswordTextController = TextEditingController();
    _userTextController = TextEditingController();
  }

  @override
  void dispose() {
    _emailTextController.dispose();
    _passwordTextController.dispose();
    _userTextController.dispose();
    _confirmPasswordTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
              vertical: 30.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('create_account'),
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr('register_subtitle_msg'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 16,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 30),

                EmailPasswordWidget(
                  controller: _userTextController,
                  labelText: context.tr('full_name'),
                  prefixIcon: Icons.person_outline_rounded,
                  textInputType: TextInputType.name,
                ),
                const SizedBox(height: 16),

                EmailPasswordWidget(
                  controller: _emailTextController,
                  labelText: context.tr('email_address'),
                  prefixIcon: Icons.email_outlined,
                  textInputType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),

                EmailPasswordWidget(
                  controller: _passwordTextController,
                  labelText: context.tr('password'),
                  prefixIcon: Icons.lock_outline_rounded,
                  isPassword: true,
                  textInputType: TextInputType.visiblePassword,
                ),
                const SizedBox(height: 16),

                EmailPasswordWidget(
                  controller: _confirmPasswordTextController,
                  labelText: context.tr('confirm_password'),
                  prefixIcon: Icons.lock_reset_rounded,
                  isPassword: true,
                  textInputType: TextInputType.visiblePassword,
                ),

                const SizedBox(height: 35),

                BasicMainButtonWidget(
                  label: context.tr('register_btn'),
                  isLoading: _isLoading,
                  callback: () => _performRegister(),
                ),

                const SizedBox(height: 24),

                Center(
                  child: Text(
                    context.tr('social_register_divider'),
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.hintColor,
                      fontFamily: 'avenir-heavy',
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                _buildSocialButtons(context),

                _buildTermsAndPrivacy(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _socialButton(
            context: context,
            icon: Icons.facebook,
            label: context.tr('facebook'),
            color: AppTheme.facebookColor,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _socialButton(
            context: context,
            icon: Icons.g_mobiledata,
            label: context.tr('google'),
            color: AppTheme.googleColor,
            isGoogle: true,
          ),
        ),
      ],
    );
  }

  Widget _socialButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    bool isGoogle = false,
  }) {
    final theme = Theme.of(context);
    return OutlinedButton(
      onPressed: () {},
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 52),
        side: BorderSide(color: theme.dividerColor, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: theme.cardColor,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: isGoogle ? 30 : 22),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: theme.textTheme.displayLarge?.color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsAndPrivacy(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: Center(
        child: Text.rich(
          TextSpan(
            style: TextStyle(
              fontFamily: 'avenir-heavy',
              fontSize: 12,
              color: theme.hintColor,
            ),
            children: [
              TextSpan(text: context.tr('agree_text')),
              TextSpan(
                text: context.tr('terms_text'),
                style: TextStyle(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
              TextSpan(text: ' ${context.tr('and_text')} '),
              TextSpan(
                text: context.tr('privacy_text'),
                style: TextStyle(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        backgroundColor: isError ? Colors.redAccent : theme.primaryColor,
      ),
    );
  }

  Future<void> _performRegister() async {
    if (_checkData()) {
      await _register();
    }
  }

  bool _checkData() {
    if (_userTextController.text.isNotEmpty &&
        _emailTextController.text.isNotEmpty &&
        _passwordTextController.text.isNotEmpty &&
        _confirmPasswordTextController.text.isNotEmpty) {
      if (_passwordTextController.text.length < 6) {
        _showSnackBar(context.tr('password_length_error'), isError: true);
        return false;
      }
      if (_passwordTextController.text != _confirmPasswordTextController.text) {
        _showSnackBar(context.tr('password_match_error'), isError: true);
        return false;
      }
      return true;
    }
    _showSnackBar(context.tr('fill_all_fields_error'), isError: true);
    return false;
  }

  Future<void> _register() async {
    setState(() => _isLoading = true);

    bool success = await ApiController().register(context, user: user);

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BottomNavScreen()),
        );
      }
    }
  }

  User get user {
    User newUser = User();
    newUser.name = _userTextController.text;
    newUser.email = _emailTextController.text;
    newUser.password = _passwordTextController.text;
    newUser.passwordConfirmation = _confirmPasswordTextController.text;
    return newUser;
  }
}
