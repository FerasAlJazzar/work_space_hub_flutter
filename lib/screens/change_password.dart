import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import 'package:work_space_hub/providers/language_provider.dart';
import '../api/api_controller.dart';
import '../widgets/auth/email_pass_widget.dart';
import '../widgets/home/main_btn_widget.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  late TextEditingController _codeController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isAr = Provider.of<LanguageProvider>(context).isArabic;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 220.0,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('images/firstImage.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.4),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            top: 50,
            left: isAr ? null : 20,
            right: isAr ? 20 : null,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  isAr ? Icons.arrow_back_ios_new : Icons.arrow_back_ios_new,
                  size: 18,
                  textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
                  color: theme.appBarTheme.iconTheme?.color,
                ),
              ),
            ),
          ),

          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(35.0),
                topRight: Radius.circular(35.0),
              ),
              boxShadow: [
                BoxShadow(
                  color: theme.shadowColor,
                  blurRadius: 15,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            margin: const EdgeInsets.only(top: 190),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('create_new_password'),
                    style: theme.textTheme.displayLarge?.copyWith(fontSize: 26),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.tr('reset_code_instruction'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      height: 1.5,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),

                  const SizedBox(height: 40),

                  EmailPasswordWidget(
                    controller: _codeController,
                    labelText: context.tr('reset_code'),
                    prefixIcon: Icons.pin_outlined,
                    textInputType: TextInputType.number,
                  ),

                  const SizedBox(height: 25),

                  EmailPasswordWidget(
                    controller: _passwordController,
                    labelText: context.tr('new_password'),
                    prefixIcon: Icons.lock_outline_rounded,
                    isPassword: true,
                    textInputType: TextInputType.visiblePassword,
                  ),

                  const SizedBox(height: 25),

                  EmailPasswordWidget(
                    controller: _confirmPasswordController,
                    labelText: context.tr('confirm_password'),
                    prefixIcon: Icons.lock_reset_rounded,
                    isPassword: true,
                    textInputType: TextInputType.visiblePassword,
                  ),

                  const SizedBox(height: 45),

                  BasicMainButtonWidget(
                    label: context.tr('update_password_btn'),
                    callback: () async {
                      bool success = await ApiController().resetPassword(
                        context,
                        code: _codeController.text,
                        password: _passwordController.text,
                        passwordConfirmation: _confirmPasswordController.text,
                      );

                      if (success) {
                        Navigator.pushNamed(
                          context,
                          '/change_completed_screen',
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
