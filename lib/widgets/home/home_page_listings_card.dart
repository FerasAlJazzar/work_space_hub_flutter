import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:work_space_hub/api/api_settings.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../booking/select_date_time.dart';
import 'main_btn_widget.dart';

class HomePageListingsCard extends StatefulWidget {
  final int roomId;
  final double price;
  final String name;
  final int size;
  final String description;
  final String image;

  const HomePageListingsCard({
    super.key,
    required this.roomId,
    required this.price,
    required this.name,
    required this.size,
    required this.description,
    required this.image,
  });

  @override
  State<HomePageListingsCard> createState() => _HomePageListingsCardState();
}

class _HomePageListingsCardState extends State<HomePageListingsCard> {
  late List<String> images;
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();

    // --- منطق معالجة الصورة مع الطباعة للـ Log ---
    String rawPath = widget.image;
    String finalImageUrl = "";

    if (rawPath.startsWith('http')) {
      finalImageUrl = rawPath;
    } else {
      // تنظيف المسار من السلاش في البداية
      String cleanPath = rawPath.startsWith('/')
          ? rawPath.substring(1)
          : rawPath;

      // بناء الرابط النهائي باستخدام ApiSettings
      finalImageUrl = "${ApiSettings.imageUrl}$cleanPath";
    }

    // 🔥 طباعة الرابط في الـ Logcat لتعرف المشكلة
    debugPrint("🚀 DEBUG_IMAGE_LOG: $finalImageUrl");
    debugPrint("🔗 RAW_PATH_FROM_SERVER: $rawPath");

    images = [finalImageUrl];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          child: CircleAvatar(
            backgroundColor: theme.cardColor.withValues(alpha: 0.9),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new,
                color: theme.iconTheme.color,
                size: 18,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            child: CircleAvatar(
              backgroundColor: theme.cardColor.withValues(alpha: 0.9),
              child: IconButton(
                icon: Icon(
                  Icons.share_outlined,
                  color: theme.iconTheme.color,
                  size: 20,
                ),
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
        decoration: BoxDecoration(
          color: theme.cardColor,
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withValues(alpha: 0.1),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BasicMainButtonWidget(
          label: context.tr('book_now_btn'),
          callback: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SelectDateTime(
                  price: widget.price,
                  roomName: widget.name,
                  roomId: widget.roomId,
                ),
              ),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.bottomCenter,
              children: [
                SizedBox(
                  height: 400,
                  width: double.infinity,
                  child: PageView.builder(
                    itemCount: images.length,
                    onPageChanged: (index) =>
                        setState(() => currentIndex = index),
                    itemBuilder: (context, index) {
                      debugPrint("🖼️ Rendering Image: ${images[index]}");

                      return CachedNetworkImage(
                        imageUrl: images[index],
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: theme.dividerColor.withValues(alpha: 0.1),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: theme.primaryColor,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: theme.dividerColor.withValues(alpha: 0.2),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.broken_image_outlined,
                                size: 50,
                                color: theme.hintColor,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                context.tr('image_error_msg') ??
                                    'Error loading image',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (images.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        images.length,
                        (index) => _buildDot(index, theme),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.name,
                              style: theme.textTheme.displayLarge?.copyWith(
                                fontSize: 24,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "${widget.price} ₪ / ${context.tr('per_day_label') ?? 'day'}",
                              style: TextStyle(
                                fontSize: 18,
                                color: theme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildSizeTag(context, theme),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildOfferCard(context, theme),
                  const SizedBox(height: 25),
                  Text(
                    context.tr('about_space_title'),
                    style: theme.textTheme.displayLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.description,
                    style: TextStyle(
                      fontSize: 15,
                      color: theme.hintColor,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    context.tr('amenities_title'),
                    style: theme.textTheme.displayLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 15),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 3.5,
                    children: [
                      _buildAmenity(
                        context,
                        Icons.wifi,
                        context.tr('amenity_wifi'),
                      ),
                      _buildAmenity(
                        context,
                        Icons.print,
                        context.tr('amenity_printing'),
                      ),
                      _buildAmenity(
                        context,
                        Icons.coffee,
                        context.tr('amenity_coffee'),
                      ),
                      _buildAmenity(
                        context,
                        Icons.tv,
                        context.tr('amenity_screens'),
                      ),
                      _buildAmenity(
                        context,
                        Icons.microwave,
                        context.tr('amenity_pantry'),
                      ),
                      _buildAmenity(
                        context,
                        Icons.desk,
                        context.tr('amenity_reception'),
                      ),
                      _buildAmenity(
                        context,
                        Icons.garage,
                        context.tr('amenity_parking'),
                      ),
                      _buildAmenity(
                        context,
                        Icons.cleaning_services,
                        context.tr('amenity_cleaning'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- دوال مساعدة (Helper Widgets) ---
  Widget _buildSizeTag(BuildContext context, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.people_outline, size: 18, color: theme.primaryColor),
          const SizedBox(width: 6),
          Text(
            '${widget.size} ${context.tr('seats_label')}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: theme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index, ThemeData theme) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(right: 6),
      height: 8,
      width: currentIndex == index ? 24 : 8,
      decoration: BoxDecoration(
        color: currentIndex == index
            ? theme.primaryColor
            : Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }

  Widget _buildOfferCard(BuildContext context, ThemeData theme) {
    return GestureDetector(
      onTap: () => _showPromoSheet(context, theme),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.stars_rounded, color: Colors.orange, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('special_offer_label'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    context.tr('offer_description_short'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Colors.orange,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildAmenity(BuildContext context, IconData icon, String label) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: theme.dividerColor.withValues(alpha: 0.05),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: theme.primaryColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: theme.textTheme.bodyMedium?.color,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showPromoSheet(BuildContext context, ThemeData theme) {
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 25),
            const Icon(
              Icons.celebration_rounded,
              size: 60,
              color: Colors.orange,
            ),
            const SizedBox(height: 15),
            Text(
              context.tr('exclusive_offer_title'),
              style: theme.textTheme.displayLarge?.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 15),
            Text(
              context.tr('exclusive_offer_details'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.hintColor,
                fontSize: 15,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                minimumSize: const Size(double.infinity, 56),
                shape: const StadiumBorder(),
              ),
              child: Text(
                context.tr('apply_coupon_btn'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
