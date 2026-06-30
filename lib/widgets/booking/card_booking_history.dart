import 'package:flutter/material.dart';
import 'package:work_space_hub/api/api_settings.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';

// ✅ التعديل: استيراد ملف الـ order فقط وحذف استيراد room.dart و desk.dart المتعارضين
import '../../models/order.dart';
import '../../models/meeting_room.dart';

class CardBookingHistory extends StatelessWidget {
  final Order? order;

  const CardBookingHistory({super.key, this.order});

  @override
  Widget build(BuildContext context) {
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
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: theme.textTheme.displayLarge?.color,
            size: 20,
          ),
        ),
        title: Text(
          context.tr('booking_details_title'),
          style: theme.textTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. كرت عرض الوحدة المحجوزة
          _buildDetailContainer(
            context,
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: _buildImageWidget(effectiveOrder),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getItemName(effectiveOrder, context),
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ID: #${effectiveOrder.id}',
                        style: TextStyle(color: theme.hintColor, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.history_toggle_off_rounded,
                  color: theme.disabledColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. كرت الحالة والمواعيد
          _buildDetailContainer(
            context,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr('status_label'),
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.withAlpha(25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        context.tr('status_completed'),
                        style: TextStyle(
                          color: theme.hintColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                Divider(height: 30, color: theme.dividerColor),
                _buildInfoRow(
                  context,
                  Icons.calendar_today_outlined,
                  context.tr('start_label'),
                  _formatDate(effectiveOrder.startDate),
                ),
                const SizedBox(height: 15),
                _buildInfoRow(
                  context,
                  Icons.history_outlined,
                  context.tr('end_label'),
                  _formatDate(effectiveOrder.endDate),
                ),
                const SizedBox(height: 15),
                _buildInfoRow(
                  context,
                  Icons.people_outline,
                  context.tr('capacity_label'),
                  '${_getItemSeats(effectiveOrder)} ${context.tr('seats')}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. كرت التكاليف
          _buildDetailContainer(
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
                Divider(height: 30, color: theme.dividerColor),
                _buildChargeRow(
                  context,
                  context.tr('total_amount'),
                  '${context.tr('currency_ils')} ${effectiveOrder.price.toStringAsFixed(2)}',
                ),
                Divider(height: 30, color: theme.dividerColor),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr('total_paid'),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        color: theme.primaryColor,
                      ),
                    ),
                    Text(
                      '${context.tr('currency_ils')} ${effectiveOrder.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        color: theme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- دالات المساعدة المصححة ---

  Widget _buildImageWidget(Order order) {
    String imagePath = _getItemImage(order);
    if (imagePath.isEmpty) {
      return Container(
        width: 70,
        height: 70,
        color: Colors.grey[200],
        child: const Icon(Icons.history, color: Colors.grey),
      );
    }
    // تنظيف مسار الصورة
    if (imagePath.startsWith('/')) imagePath = imagePath.substring(1);

    return Image.network(
      '${ApiSettings.imageUrl}$imagePath',
      width: 70,
      height: 70,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        width: 70,
        height: 70,
        color: Colors.grey[300],
        child: const Icon(Icons.image_not_supported),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return "";
    String d = date.toString();
    return d.contains(' ') ? d.split(' ')[0] : d;
  }

  String _getItemName(Order order, BuildContext context) {
    final item = order.item;
    if (item is Room) return item.name;
    if (item is Desk) return item.name;
    if (item is MeetingRoom) return item.name;

    if (item is Map) return item['name'] ?? context.tr('workspace');
    return context.tr('workspace');
  }

  String _getItemImage(Order order) {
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
    return 0;
  }

  Widget _buildDetailContainer(BuildContext context, {required Widget child}) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withAlpha(15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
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
        Icon(icon, size: 20, color: theme.primaryColor),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: theme.hintColor, fontSize: 12)),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: theme.textTheme.displayLarge?.color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChargeRow(BuildContext context, String label, String amount) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: theme.hintColor, fontSize: 14)),
        Text(
          amount,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: theme.textTheme.displayLarge?.color,
          ),
        ),
      ],
    );
  }
}
