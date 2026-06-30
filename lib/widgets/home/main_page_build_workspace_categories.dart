import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:work_space_hub/api/api_settings.dart'; // إضافة ملف الإعدادات
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../../api/api_controller.dart';
import '../../core/theme/app_theme.dart';
import '../workspace/build_no_data_text.dart';

class WorkspaceCategories extends StatefulWidget {
  const WorkspaceCategories({super.key});

  @override
  State<WorkspaceCategories> createState() => _WorkspaceCategoriesState();
}

class _WorkspaceCategoriesState extends State<WorkspaceCategories> {
  late Future<List<dynamic>> _categoriesFuture;
  int _selectedIndex = -1;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = ApiController().workSpaceCategory();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return SizedBox(
      height: 125,
      child: FutureBuilder<List<dynamic>>(
        future: _categoriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                color: AppTheme.primaryColor,
                strokeWidth: 2,
              ),
            );
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                var category = snapshot.data![index];
                bool isSelected = _selectedIndex == index;

                String categoryName = category.name;

                String categoryImage = category.image ?? "";
                String fullImageUrl = "";
                if (categoryImage.isNotEmpty) {
                  fullImageUrl = categoryImage.startsWith('http')
                      ? categoryImage
                      : "${ApiSettings.imageUrl}${categoryImage.startsWith('/') ? categoryImage.substring(1) : categoryImage}";
                }

                return GestureDetector(
                  onTap: () => setState(() => _selectedIndex = index),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 20),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 68,
                          height: 68,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : AppTheme.primaryColor.withValues(
                                      alpha: 0.08,
                                    ),
                              shape: BoxShape.circle,
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppTheme.primaryColor.withValues(
                                          alpha: isDark ? 0.5 : 0.3,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: ClipOval(
                              child: fullImageUrl.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: fullImageUrl,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Center(
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 1,
                                            color: isSelected
                                                ? Colors.white
                                                : AppTheme.primaryColor,
                                          ),
                                        ),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Icon(
                                            Icons.category_rounded,
                                            color: isSelected
                                                ? Colors.white
                                                : AppTheme.primaryColor,
                                            size: 28,
                                          ),
                                    )
                                  : Icon(
                                      Icons.category_rounded,
                                      color: isSelected
                                          ? Colors.white
                                          : AppTheme.primaryColor,
                                      size: 28,
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          categoryName,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w900
                                : FontWeight.w600,
                            fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
                            color: isSelected
                                ? AppTheme.primaryColor
                                : (isDark
                                      ? Colors.white70
                                      : AppTheme.secondaryColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else {
            return buildNoDataText(
              context: context,
              message: context.tr('no_categories_msg'),
            );
          }
        },
      ),
    );
  }
}
