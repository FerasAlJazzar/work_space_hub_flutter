import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:work_space_hub/widgets/shimmer/shimmer_image.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../../core/theme/app_theme.dart';
import '../home/home_page_listings_card.dart';
import '../shimmer/shimmer_list.dart';

// 🔥 الخطوة الأهم: تأكد من أن هذا المسار يؤدي إلى ملف كلاس Room عندك
// import 'package:work_space_hub/models/room_model.dart';

class BelongsToWorkSpace extends StatelessWidget {
  final Future<List<dynamic>> future;
  final String searchQuery;

  const BelongsToWorkSpace({
    super.key,
    required this.future,
    this.searchQuery = "",
  });

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return FutureBuilder<List<dynamic>>(
      future: future,
      builder: (context, snapshot) {
        // 🔍 طباعة الحالة في الـ Console للمتابعة
        debugPrint("🔍 [LOG] Connection State: ${snapshot.connectionState}");

        if (snapshot.hasError) {
          debugPrint("❌ [LOG] API Error: ${snapshot.error}");
          return _buildErrorState(context);
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ShimmerList(count: 3);
        }

        if (snapshot.hasData) {
          final List<dynamic> allItems = snapshot.data!;
          debugPrint("✅ [LOG] Items count: ${allItems.length}");

          if (allItems.isEmpty) return _buildNoData(context, isAr);

          // فلترة العناصر بناءً على البحث
          final filteredItems = allItems.where((item) {
            final String name = _safeExtract(item, 'name').toLowerCase();
            return name.contains(searchQuery.toLowerCase());
          }).toList();

          if (filteredItems.isEmpty && searchQuery.isNotEmpty) {
            return _buildNoSearchResults(context, isAr);
          }

          if (filteredItems.isEmpty) return _buildNoData(context, isAr);

          return ListView.separated(
            separatorBuilder: (context, index) => const SizedBox(height: 20),
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredItems.length,
            itemBuilder: (context, index) {
              return _buildModernCard(context, filteredItems[index], isAr);
            },
          );
        } else {
          return _buildNoData(context, isAr);
        }
      },
    );
  }

  String _safeExtract(dynamic item, String key) {
    try {
      if (item == null) return "";

      if (item is! Map) {
        final dynamic room = item;
        switch (key) {
          case 'id':
            return (room.id ?? "").toString();
          case 'name':
            return (room.name ?? "").toString();
          case 'price':
            return (room.price ?? "0").toString();
          case 'size':
            return (room.size ?? "0").toString();
          case 'image':
            return (room.image ?? "").toString();
          case 'description':
            return (room.description ?? "").toString();
          default:
            return "";
        }
      }

      return (item[key] ?? "").toString();
    } catch (e) {
      return "";
    }
  }

  Widget _buildModernCard(BuildContext context, dynamic item, bool isAr) {
    final theme = Theme.of(context);

    // استخراج القيم وتجهيزها
    final String idStr = _safeExtract(item, 'id');
    final int roomId = int.tryParse(idStr) ?? 0;
    final double numericPrice =
        double.tryParse(_safeExtract(item, 'price')) ?? 0.0;
    final int sizeInt = int.tryParse(_safeExtract(item, 'size')) ?? 0;
    final String name = _safeExtract(item, 'name');
    final String image = _safeExtract(item, 'image');
    final String description = _safeExtract(item, 'description');

    return GestureDetector(
      onTap: () {
        debugPrint("🚀 [LOG] Navigating to: $name");
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HomePageListingsCard(
              roomId: roomId,
              price: numericPrice,
              name: name,
              size: sizeInt,
              description: description,
              image: image,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: CachedNetworkImage(
                imageUrl: image,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => const ShimmerImage(height: 200),
                errorWidget: (context, url, error) => Container(
                  height: 200,
                  color: theme.dividerColor,
                  child: const Icon(Icons.broken_image, size: 40),
                ),
              ),
            ),
            // بيانات الغرفة
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontSize: 18,
                            fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$sizeInt ${context.tr('seats_available')}',
                          style: TextStyle(
                            color: theme.hintColor,
                            fontFamily: isAr ? 'tajawal' : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$numericPrice ₪',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSearchResults(BuildContext context, bool isAr) => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Text(isAr ? "لا توجد نتائج للبحث" : "No search results"),
    ),
  );

  Widget _buildNoData(BuildContext context, bool isAr) => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Text(context.tr('no_workspaces')),
    ),
  );

  Widget _buildErrorState(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Text(context.tr('error_loading_data')),
    ),
  );
}
