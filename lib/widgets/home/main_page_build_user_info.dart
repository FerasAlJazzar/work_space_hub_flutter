import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:work_space_hub/api/api_settings.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../../models/user.dart';
import '../../storage_local/shared_preferences_controller.dart';

Widget buildUserInfo(
  BuildContext context,
  TextEditingController searchController,
) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final isAr = Localizations.localeOf(context).languageCode == 'ar';

  User? user = SharedPrefController().getUser();
  String displayName = (user.name != null && user.name!.trim().isNotEmpty)
      ? user.name!.trim().split(' ')[0]
      : (isAr ? 'زائر' : 'Guest');

  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: theme.primaryColor, // لون موحد بدل الجرادينت اللي ممكن يعمل فصل
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(30),
        bottomRight: Radius.circular(30),
      ),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 25, top: 10),
        child: Column(
          children: [
            // معلومات المستخدم
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${context.tr('hello_prefix')}, $displayName 👋',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          fontFamily: isAr ? 'tajawal' : null,
                        ),
                      ),
                      Text(
                        context.tr('header_subtitle'),
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontFamily: isAr ? 'tajawal' : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            // ✅ السيرش الوحيد والمثالي
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Container(
                height: 55,
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: context.tr('search_hint_main'),
                    prefixIcon: Icon(Icons.search, color: theme.primaryColor),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
