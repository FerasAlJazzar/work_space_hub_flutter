import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../api/api_controller.dart';
import '../models/user.dart';
import '../storage_local/shared_preferences_controller.dart';
import '../widgets/settings/settings_list_title_widget.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoading = false;
  late User _user;

  @override
  void initState() {
    super.initState();
    _user = SharedPrefController().getUser();
  }

  void _refreshUserData() {
    setState(() {
      _user = SharedPrefController().getUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              _buildSettingsGroup(
                context: context,
                title: context.tr('account_settings'),
                items: [
                  SettingListTileWidget(
                    listTileName: context.tr('personal_info'),
                    leadingIcon: Icons.badge_outlined,
                    destinationRoute: '/personal_information_screen',
                    onTap: () async {
                      await Navigator.pushNamed(
                        context,
                        '/personal_information_screen',
                      );
                      _refreshUserData();
                    },
                  ),
                  SettingListTileWidget(
                    listTileName: context.tr('payment_methods'),
                    leadingIcon: Icons.account_balance_wallet_outlined,
                    destinationRoute: '/',
                  ),
                  SettingListTileWidget(
                    listTileName: context.tr('favorites'),
                    leadingIcon: Icons.bookmark_border_rounded,
                    destinationRoute: '/favorite_screen',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildSettingsGroup(
                context: context,
                title: context.tr('app_settings_group'),
                items: [
                  SettingListTileWidget(
                    listTileName: context.tr('general_settings'),
                    leadingIcon: Icons.tune_rounded,
                    destinationRoute: '/settings_screen',
                  ),
                  SettingListTileWidget(
                    listTileName: context.tr('help_center'),
                    leadingIcon: Icons.support_agent_rounded,
                    destinationRoute: '/',
                  ),
                  SettingListTileWidget(
                    listTileName: context.tr('feedback'),
                    leadingIcon: Icons.chat_bubble_outline_rounded,
                    destinationRoute: '/',
                  ),
                ],
              ),
              const SizedBox(height: 40),
              _buildLogoutButton(context),
              const SizedBox(height: 40),
              _buildFooter(context),
              const SizedBox(height: 100),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: Center(
                child: CircularProgressIndicator(color: theme.primaryColor),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    String displayName =
        (_user.nickname != null && _user.nickname!.trim().isNotEmpty)
        ? _user.nickname!
        : (_user.name ?? 'Guest User');

    return SizedBox(
      height: 230,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            height: 210,
            width: double.infinity,
            decoration: BoxDecoration(
              color: theme.primaryColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(50),
                bottomRight: Radius.circular(50),
              ),
            ),
          ),
          Positioned(
            top: 60,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    backgroundImage:
                        (_user.imageUrl != null && _user.imageUrl!.isNotEmpty)
                        ? NetworkImage(_user.imageUrl!)
                        : const AssetImage('images/profile.png')
                              as ImageProvider,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  displayName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsGroup({
    required BuildContext context,
    required String title,
    required List<Widget> items,
  }) {
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
                color: theme.hintColor,
                fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
              ),
            ),
          ),
          ...items,
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: ElevatedButton.icon(
        onPressed: _handleLogout,
        icon: const Icon(
          Icons.logout_rounded,
          color: Colors.redAccent,
          size: 20,
        ),
        label: Text(
          context.tr('log_out'),
          style: TextStyle(
            color: Colors.redAccent,
            fontWeight: FontWeight.bold,
            fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
            fontSize: 16,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.cardColor,
          minimumSize: const Size(double.infinity, 58),
          elevation: 0,
          side: BorderSide(
            color: Colors.redAccent.withValues(alpha: 0.3),
            width: 1.5,
          ),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Image.asset(
          'images/logo.png',
          height: 35,
          color: theme.hintColor.withValues(alpha: 0.5),
        ),
        const SizedBox(height: 10),
        Text(
          '${context.tr('app_name')} v1.0.2',
          style: TextStyle(color: theme.hintColor, fontSize: 12),
        ),
      ],
    );
  }

  Future<void> _handleLogout() async {
    setState(() => _isLoading = true);
    bool result = await ApiController().logout();
    setState(() => _isLoading = false);
    if (result && mounted) {
      Navigator.pushReplacementNamed(context, '/login_register_screen');
    }
  }
}
