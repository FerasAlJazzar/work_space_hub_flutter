import 'package:flutter/material.dart';
import 'package:work_space_hub/api/api_settings.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';

// ✅ التعديلات: استيراد الموديلات اللازمة
import '../../models/order.dart';
import '../../models/meeting_room.dart';

class CardBookingOnGoing extends StatelessWidget {
  final Order? order;

  const CardBookingOnGoing({super.key, this.order});

  @override
  Widget build(BuildContext context) {
    // الحصول على الطلب سواء ممرر مباشرة أو عبر الـ Arguments
    final Order? effectiveOrder =
        order ?? ModalRoute.of(context)?.settings.arguments as Order?;
    final theme = Theme.of(context);

    if (effectiveOrder == null) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.cardColor,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
            context,
            '/bottom_nav_screen',
            (route) => false,
          ),
          icon: Icon(Icons.home_rounded, color: theme.primaryColor),
        ),
        title: Text(
          context.tr('ongoing_booking_title'),
          style: theme.textTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Center(
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: Colors.green,
                    size: 70,
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    context.tr('payment_success_msg') ?? "Success!",
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                _buildCardWrapper(
                  context,
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: _buildImageWidget(effectiveOrder),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getItemName(effectiveOrder, context),
                              style: theme.textTheme.displayLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              effectiveOrder.id == 0
                                  ? (Localizations.localeOf(
                                              context,
                                            ).languageCode ==
                                            'ar'
                                        ? "قيد المزامنة..."
                                        : "Syncing...")
                                  : 'ID: #${effectiveOrder.id}',
                              style: TextStyle(color: theme.hintColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                _buildCardWrapper(
                  context,
                  child: Column(
                    children: [
                      _buildTimeRow(
                        context,
                        context.tr('check_in'),
                        _formatDate(effectiveOrder.startDate),
                      ),
                      const SizedBox(height: 15),
                      _buildTimeRow(
                        context,
                        context.tr('check_out'),
                        _formatDate(effectiveOrder.endDate),
                      ),
                      const Divider(height: 30),
                      // ملاحظة: المقاعد قد لا تتوفر في الحجز المحلي إلا لو قمت بحفظها، لذا سنضع قيمة افتراضية
                      _buildTimeRow(
                        context,
                        context.tr('capacity_label'),
                        '${_getItemSeats(effectiveOrder)} ${context.tr('seats')}',
                      ),
                      const SizedBox(height: 15),
                      _buildTimeRow(
                        context,
                        context.tr('total_paid'),
                        '${effectiveOrder.price.toStringAsFixed(2)} ₪',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildHomeButton(context, theme),
        ],
      ),
    );
  }

  // --- دوال المساعدة المُعدلة لتعمل مع بيانات سترايب المحلية ---

  Widget _buildImageWidget(Order order) {
    String imagePath = _getItemImage(order);

    if (imagePath.isEmpty) {
      return Container(
        width: 80,
        height: 80,
        color: Colors.grey[200],
        child: const Icon(Icons.workspace_premium, color: Colors.grey),
      );
    }

    if (imagePath.startsWith('/')) imagePath = imagePath.substring(1);

    return Image.network(
      '${ApiSettings.imageUrl}$imagePath',
      width: 80,
      height: 80,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        width: 80,
        height: 80,
        color: Colors.grey[200],
        child: const Icon(Icons.broken_image, color: Colors.grey),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return "";
    String d = date.toString();
    return d.contains(' ') ? d.split(' ')[0] : d;
  }

  String _getItemName(Order order, BuildContext context) {
    // دعم البيانات المحلية (id=0)
    if (order.id == 0) {
      final rawData = order.toJson();
      if (rawData['item_name'] != null) return rawData['item_name'];
    }

    final item = order.item;
    if (item is Room) return item.name;
    if (item is Desk) return item.name;
    if (item is MeetingRoom) return item.name;
    if (item is Map)
      return item['name'] ?? item['room_name'] ?? context.tr('workspace');
    return context.tr('workspace');
  }

  String _getItemImage(Order order) {
    // دعم البيانات المحلية (id=0)
    if (order.id == 0) {
      final rawData = order.toJson();
      if (rawData['item_image'] != null) return rawData['item_image'];
    }

    final item = order.item;
    if (item is Room) return item.image;
    if (item is Desk) return item.image;
    if (item is MeetingRoom) return item.image;
    if (item is Map) return item['image'] ?? '';
    return '';
  }

  int _getItemSeats(Order order) {
    final item = order.item;
    // إذا كان حجز محلي، قد لا نملك عدد المقاعد في الـ JSON، نعيد 0 أو قيمة مخزنة
    if (item is Room) return item.size;
    if (item is Desk) return item.size ?? 0;
    if (item is MeetingRoom) return item.size;
    if (item is Map) return item['size'] ?? item['capacity'] ?? 0;
    return 0;
  }

  // بقية دوال الـ UI...
  Widget _buildCardWrapper(BuildContext context, {required Widget child}) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildTimeRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: theme.hintColor)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildHomeButton(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.primaryColor,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
            context,
            '/bottom_nav_screen',
            (route) => false,
          ),
          child: Text(
            context.tr('back_to_home'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
