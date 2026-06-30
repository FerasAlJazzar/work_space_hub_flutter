import 'package:flutter/material.dart';
import 'package:work_space_hub/api/api_settings.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';

// ✅ التعديل: استيراد الموديلات اللازمة
import '../../models/order.dart';
import '../../models/meeting_room.dart';

class CardBookingPending extends StatelessWidget {
  final Order order;

  const CardBookingPending({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.cardColor,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: theme.textTheme.displayLarge?.color,
            size: 20,
          ),
        ),
        title: Text(
          context.tr('pending_reservation_title'),
          style: theme.textTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. قسم الصورة والمعلومات الأساسية
          _buildCardWrapper(
            context,
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: _buildImageWidget(order),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getItemName(order, context),
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        order.id == 0
                            ? (isArabic(context)
                                  ? "قيد المزامنة..."
                                  : "Syncing...")
                            : '${context.tr('order_no')} #${order.id}',
                        style: TextStyle(color: theme.hintColor, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.hourglass_empty, color: Colors.orange[400]),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. تفاصيل الحجز
          _buildCardWrapper(
            context,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr('booking_details'),
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    _buildStatusChip(
                      context.tr('status_pending'),
                      Colors.orange,
                    ),
                  ],
                ),
                Divider(height: 30, color: theme.dividerColor),
                _buildInfoRow(
                  context,
                  Icons.calendar_month,
                  context.tr('start_label'),
                  _formatDate(order.startDate),
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  context,
                  Icons.access_time,
                  context.tr('end_label'),
                  _formatDate(order.endDate),
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  context,
                  Icons.groups_outlined,
                  context.tr('capacity_label'),
                  '${_getItemSeats(order)} ${context.tr('people_unit')}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. طريقة الدفع
          _buildCardWrapper(
            context,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.payment,
                    color: theme.primaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${context.tr('payment_method')}:',
                  style: TextStyle(color: theme.hintColor),
                ),
                const Spacer(),
                Text(
                  (order.status == 'paid' || order.status == 'confirmed')
                      ? (isArabic(context) ? "بطاقة ائتمان" : "Credit Card")
                      : context.tr('pay_at_host'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: theme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 4. تفاصيل التكلفة
          _buildCardWrapper(
            context,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('booking_charges'),
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 15),
                _buildPriceRow(
                  context,
                  context.tr('price_label'),
                  '${order.price.toStringAsFixed(2)} ₪',
                ),
                Divider(height: 30, color: theme.dividerColor),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr('total_due'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: theme.primaryColor,
                      ),
                    ),
                    Text(
                      '${order.price.toStringAsFixed(2)} ₪',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: theme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // --- دوال المساعدة المطورة ---

  bool isArabic(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar';

  Widget _buildImageWidget(Order order) {
    String imagePath = _getItemImage(order);
    if (imagePath.isEmpty) {
      return Container(
        width: 75,
        height: 75,
        color: Colors.grey[200],
        child: const Icon(Icons.workspace_premium, color: Colors.grey),
      );
    }
    if (imagePath.startsWith('/')) imagePath = imagePath.substring(1);

    return Image.network(
      '${ApiSettings.imageUrl}$imagePath',
      width: 75,
      height: 75,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        width: 75,
        height: 75,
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
    if (item is Room) return item.size;
    if (item is Desk) return item.size ?? 0;
    if (item is MeetingRoom) return item.size;
    if (item is Map) return item['size'] ?? item['capacity'] ?? 0;
    return 0;
  }

  Widget _buildCardWrapper(BuildContext context, {required Widget child}) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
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

  Widget _buildStatusChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.hintColor.withValues(alpha: 0.5)),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(color: theme.hintColor)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: theme.textTheme.displayLarge?.color,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(BuildContext context, String label, String price) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: theme.hintColor)),
        Text(
          price,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: theme.textTheme.displayLarge?.color,
          ),
        ),
      ],
    );
  }
}
