import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';

class RegisterCompleted extends StatelessWidget {
  const RegisterCompleted({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Image.asset('images/logo.png', height: 100),
              ),

              const SizedBox(height: 40),

              Text(
                context.tr('welcome_cospace'),
                style: theme.textTheme.displayLarge?.copyWith(fontSize: 26),
              ),

              const SizedBox(height: 16),

              Text(
                context.tr('register_success_desc'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  color: isDark ? Colors.grey[400] : Colors.grey.shade600,
                  height: 1.5,
                ),
              ),

              const Spacer(flex: 2),

              _buildButton(
                context,
                text: context.tr('complete_profile'),
                isPrimary: true,
                onPressed: () => Navigator.pushReplacementNamed(
                  context,
                  '/edit_profile_screen',
                ),
              ),

              const SizedBox(height: 16),

              _buildButton(
                context,
                text: context.tr('go_home_page'),
                isPrimary: false,
                onPressed: () => Navigator.pushReplacementNamed(
                  context,
                  '/bottom_nav_screen',
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton(
      BuildContext context, {
        required String text,
        required bool isPrimary,
        required VoidCallback onPressed,
      }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      decoration: isPrimary
          ? BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: theme.primaryColor.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      )
          : null,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? theme.primaryColor : Colors.transparent,
          foregroundColor: isPrimary ? Colors.white : theme.primaryColor,
          elevation: 0,
          minimumSize: const Size(double.infinity, 58),
          side: isPrimary
              ? BorderSide.none
              : BorderSide(color: theme.primaryColor, width: 1.5),
          shape: const StadiumBorder(),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            fontFamily: 'avenir-heavy',
          ),
        ),
      ),
    );
  }
}