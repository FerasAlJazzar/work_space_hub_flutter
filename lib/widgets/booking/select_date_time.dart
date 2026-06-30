import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import 'package:work_space_hub/models/order.dart';
import 'booking_review.dart';

class SelectDateTime extends StatefulWidget {
  final double price; // سعر اليوم الواحد
  final String roomName;
  final int roomId;

  const SelectDateTime({
    super.key,
    required this.price,
    required this.roomName,
    required this.roomId,
  });

  @override
  State<SelectDateTime> createState() => _SelectDateTimeState();
}

class _SelectDateTimeState extends State<SelectDateTime> {
  DateTime? _startDate;
  DateTime? _endDate;

  // دالة لحساب عدد الأيام
  int _calculateDays() {
    if (_startDate == null || _endDate == null) return 1;
    int days = _endDate!.difference(_startDate!).inDays;
    return days <= 0 ? 1 : days; // إذا كان نفس اليوم نعتبره يوماً واحداً
  }

  void _onSelectionChanged(DateRangePickerSelectionChangedArgs args) {
    setState(() {
      if (args.value is PickerDateRange) {
        _startDate = args.value.startDate;
        _endDate = args.value.endDate;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final String locale = Localizations.localeOf(context).languageCode;
    final DateFormat formatter = DateFormat('EEE, MMM dd', locale);
    final DateFormat apiFormatter = DateFormat('yyyy-MM-dd');

    // حساب السعر الإجمالي بناءً على الأيام المختارة
    int totalDays = _calculateDays();
    double totalPrice = totalDays * widget.price;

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
            size: 20,
            color: theme.textTheme.displayLarge?.color,
          ),
        ),
        title: Text(
          context.tr('select_dates_title'),
          style: theme.textTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                _buildDateBox(
                  context,
                  context.tr('check_in'),
                  _startDate,
                  formatter,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(
                    Icons.arrow_forward,
                    color: theme.hintColor.withValues(alpha: 0.5),
                    size: 20,
                  ),
                ),
                _buildDateBox(
                  context,
                  context.tr('check_out'),
                  _endDate,
                  formatter,
                ),
              ],
            ),
          ),

          const Divider(thickness: 1, height: 1),

          // التقويم اختيار النطاق
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: SfDateRangePicker(
                onSelectionChanged: _onSelectionChanged,
                selectionMode: DateRangePickerSelectionMode.range,
                minDate: DateTime.now(),
                // منع حجز تواريخ قديمة
                rangeSelectionColor: theme.primaryColor.withValues(alpha: 0.15),
                startRangeSelectionColor: theme.primaryColor,
                endRangeSelectionColor: theme.primaryColor,
                todayHighlightColor: theme.primaryColor,
              ),
            ),
          ),

          // الحاوية السفلية للملخص والزر
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black45 : Colors.black12,
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ملخص السعر يظهر فقط عند اكتمال اختيار التواريخ
                  if (_startDate != null && _endDate != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${context.tr('total_price')} ($totalDays ${context.tr('days')})",
                                style: TextStyle(
                                  color: theme.hintColor,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                "${totalPrice.toStringAsFixed(2)} ₪",
                                style: TextStyle(
                                  color: theme.primaryColor,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Icon(
                            Icons.info_outline,
                            color: theme.hintColor.withValues(alpha: 0.5),
                          ),
                        ],
                      ),
                    ),

                  ElevatedButton(
                    onPressed: (_startDate != null && _endDate != null)
                        ? () {
                            final tempOrder = Order(
                              id: 0,
                              itemType: 'App\\Models\\Room',
                              itemId: widget.roomId,
                              status: 'pending',
                              details:
                                  "${widget.roomName} ($totalDays ${context.tr('days')})",
                              price: totalPrice,
                              startDate: apiFormatter.format(_startDate!),
                              endDate: apiFormatter.format(_endDate!),
                              item: null,
                            );

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    BookingReview(order: tempOrder),
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      backgroundColor: theme.primaryColor,
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                    child: Text(
                      context.tr('review_booking_btn'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateBox(
    BuildContext context,
    String title,
    DateTime? date,
    DateFormat formatter,
  ) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: date != null
                ? theme.primaryColor.withValues(alpha: 0.3)
                : Colors.transparent,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: theme.hintColor, fontSize: 12)),
            const SizedBox(height: 5),
            Text(
              date != null
                  ? formatter.format(date)
                  : context.tr('select_date_hint'),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: date != null
                    ? theme.textTheme.displayLarge?.color
                    : theme.hintColor.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
