import 'package:flutter/material.dart';
import 'package:work_space_hub/api/api_settings.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import 'package:work_space_hub/models/order.dart';
import 'package:work_space_hub/models/meeting_room.dart';
import '../../core/services/stripe_service.dart';

class BookingReview extends StatefulWidget {
  final Order order;

  const BookingReview({super.key, required this.order});

  @override
  State<BookingReview> createState() => _BookingReviewState();
}

class _BookingReviewState extends State<BookingReview> {
  bool isCardSelected = true;
  bool isLoading = false;

  bool get isArabic => Localizations.localeOf(context).languageCode == 'ar';

  // --- دوال مساعدة لجلب البيانات الحقيقية ---
  String _getItemName(Order order) {
    final dynamic item = order.item;
    if (item == null) return isArabic ? "مساحة عمل" : "Workspace";
    if (item is Map)
      return item['name'] ??
          item['room_name'] ??
          (isArabic ? "مساحة عمل" : "Workspace");
    try {
      return item.name;
    } catch (e) {
      return isArabic ? "مساحة عمل" : "Workspace";
    }
  }

  String _getItemImage(Order order) {
    final dynamic item = order.item;
    String path = "";
    if (item is Map) {
      path = item['image'] ?? "";
    } else {
      try {
        path = item.image;
      } catch (e) {
        path = "";
      }
    }
    if (path.startsWith('/')) path = path.substring(1);
    return path;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(
          context.tr('booking_review_title'),
          style: theme.textTheme.displayLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: theme.cardColor,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: theme.textTheme.displayLarge?.color,
            size: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // الجزء القابل للتمرير (المحتوى)
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. كرت معلومات العنصر
                    _buildSectionCard(
                      context,
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              '${ApiSettings.imageUrl}${_getItemImage(widget.order)}',
                              width: 90,
                              height: 90,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    width: 90,
                                    height: 90,
                                    color: theme.dividerColor.withValues(
                                      alpha: 0.1,
                                    ),
                                    child: Icon(
                                      Icons.broken_image,
                                      color: theme.hintColor,
                                    ),
                                  ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _getItemName(widget.order),
                                  style: theme.textTheme.displayLarge?.copyWith(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  widget.order.details,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.hintColor,
                                    fontSize: 13,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2. كرت تفاصيل الحجز والفاتورة
                    _buildSectionCard(
                      context,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDetailRow(
                            context,
                            Icons.calendar_month_outlined,
                            context.tr('start_date'),
                            widget.order.startDate,
                          ),
                          _buildDetailRow(
                            context,
                            Icons.calendar_today_outlined,
                            context.tr('end_date'),
                            widget.order.endDate,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Divider(),
                          ),
                          _buildDetailRow(
                            context,
                            Icons.payments_outlined,
                            isArabic ? "المبلغ الإجمالي" : "Total Amount",
                            '${widget.order.price.toStringAsFixed(2)} ₪',
                            isPrice: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3. كرت طريقة الدفع
                    _buildSectionCard(
                      context,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('payment_method'),
                            style: theme.textTheme.displayLarge?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildPaymentOption(
                            context,
                            title: context.tr('credit_card_pay'),
                            icon: Icons.credit_card_rounded,
                            isSelected: isCardSelected,
                            onTap: () => setState(() => isCardSelected = true),
                          ),
                          const SizedBox(height: 12),
                          _buildPaymentOption(
                            context,
                            title: context.tr('pay_at_host'),
                            icon: Icons.account_balance_wallet_outlined,
                            isSelected: !isCardSelected,
                            onTap: () => setState(() => isCardSelected = false),
                          ),
                        ],
                      ),
                    ),
                    // مسافة إضافية صغيرة لضمان عدم التصاق آخر كرت بالزر عند التمرير
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // 4. منطقة الزر السفلي مع Padding إضافي محترم
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              // الـ 32 من الأسفل هي الـ Padding الإضافي
              decoration: BoxDecoration(
                color: theme.cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: isLoading ? null : _handleBookingAction,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 60),
                  backgroundColor: theme.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        isCardSelected
                            ? "${context.tr('pay_now')} ${widget.order.price.toStringAsFixed(2)} ₪"
                            : context.tr('confirm_booking_btn'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleBookingAction() async {
    if (isCardSelected) {
      setState(() => isLoading = true);

      Map<String, dynamic> bookingData = {
        'item_id': widget.order.itemId,
        'item_type': widget.order.itemType,
        'start_date': widget.order.startDate,
        'end_date': widget.order.endDate,
        'amount': widget.order.price,
        'hub_id': widget.order.hubId ?? 1,
        'details': widget.order.details,
        'item_name': _getItemName(widget.order),
        'item_image': _getItemImage(widget.order),
      };

      await StripeService.makePayment(
        context,
        widget.order.price.toStringAsFixed(2),
        currency: 'ILS',
        bookingData: bookingData,
      );

      if (mounted) setState(() => isLoading = false);
    } else {
      _confirmCashBooking(context);
    }
  }

  void _confirmCashBooking(BuildContext context) {
    widget.order.status = 'pending';
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/book_space_Payment_Completed',
      (route) => false,
      arguments: widget.order,
    );
  }

  Widget _buildPaymentOption(
    BuildContext context, {
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.primaryColor.withValues(alpha: 0.08)
              : theme.cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected
                ? theme.primaryColor
                : theme.dividerColor.withValues(alpha: 0.2),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? theme.primaryColor : theme.hintColor,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected
                    ? theme.primaryColor
                    : theme.textTheme.displayLarge?.color,
              ),
            ),
            const Spacer(),
            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_off,
              color: isSelected
                  ? theme.primaryColor
                  : theme.hintColor.withValues(alpha: 0.3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(BuildContext context, {required Widget child}) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value, {
    bool isPrice = false,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isPrice ? Colors.green : theme.primaryColor,
          ),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: TextStyle(color: theme.hintColor, fontSize: 14),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isPrice ? 18 : 14,
              color: isPrice
                  ? Colors.green
                  : theme.textTheme.displayLarge?.color,
            ),
          ),
        ],
      ),
    );
  }
}
