import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import 'package:work_space_hub/models/order.dart';
import 'booking_review.dart';

class MyDateTimePicker extends StatefulWidget {
  final double? roomPrice;
  final int? roomId;
  final String? roomName;

  const MyDateTimePicker({
    super.key,
    this.roomPrice,
    this.roomId,
    this.roomName,
  });

  @override
  _MyDateTimePickerState createState() => _MyDateTimePickerState();
}

class _MyDateTimePickerState extends State<MyDateTimePicker> {
  String _selectedRange = 'Not Selected';
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedCheckinTime;
  String? _selectedCheckoutTime;

  // قائمة أوقات محسنة لتغطية اليوم بالكامل
  final List<String> _times = [
    '08:00 AM',
    '09:00 AM',
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '01:00 PM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
    '05:00 PM',
    '06:00 PM',
    '07:00 PM',
  ];

  // دالة حساب عدد الأيام بدقة
  int _calculateDays() {
    if (_startDate == null || _endDate == null) return 1;
    // حساب الفرق بين التاريخين
    int days = _endDate!.difference(_startDate!).inDays;
    // إذا اختار المستخدم نفس اليوم (أو كان الفرق 0) نعتبرها يوماً واحداً
    return days <= 0 ? 1 : days;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    int totalDays = _calculateDays();
    double pricePerDay = widget.roomPrice ?? 0.0;
    double totalPrice = totalDays * pricePerDay;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.cardColor,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: theme.textTheme.displayLarge?.color,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.tr('select_date_time_title'),
          style: theme.textTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // قسم اختيار التاريخ (الرزنامة)
            Padding(
              padding: const EdgeInsets.all(10),
              child: SfDateRangePicker(
                selectionMode: DateRangePickerSelectionMode.range,
                rangeSelectionColor: theme.primaryColor.withValues(alpha: 0.15),
                startRangeSelectionColor: theme.primaryColor,
                endRangeSelectionColor: theme.primaryColor,
                todayHighlightColor: theme.primaryColor,
                minDate: DateTime.now(),
                // يمنع اختيار تواريخ قديمة
                onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
                  if (args.value is PickerDateRange) {
                    setState(() {
                      _startDate = args.value.startDate;
                      _endDate = args.value.endDate;
                      if (_startDate != null && _endDate != null) {
                        _selectedRange =
                            '${_startDate.toString().split(' ')[0]} - ${_endDate.toString().split(' ')[0]}';
                      }
                    });
                  }
                },
              ),
            ),

            const Divider(),

            // قسم اختيار وقت الدخول والخروج
            _buildTimeSection(context, context.tr('check_in_time'), true),
            const SizedBox(height: 10),
            _buildTimeSection(context, context.tr('check_out_time'), false),

            const SizedBox(height: 25),

            // كرت ملخص السعر (يظهر فقط عند اختيار التاريخ)
            if (_startDate != null && _endDate != null)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.primaryColor.withValues(alpha: 0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildSummaryRow(
                      context.tr('room_name'),
                      widget.roomName ?? "N/A",
                    ),
                    _buildSummaryRow(
                      "${context.tr('duration')} ($totalDays ${context.tr('days')})",
                      "\$$pricePerDay / day",
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.tr('total_price'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          "\$${totalPrice.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            // زر الانتقال للمراجعة
            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed:
                    (_selectedCheckinTime != null &&
                        _selectedCheckoutTime != null &&
                        _startDate != null &&
                        _endDate != null)
                    ? () {
                        // تجهيز البيانات لإرسالها
                        final String startFormatted =
                            "${_startDate.toString().split(' ')[0]} $_selectedCheckinTime";
                        final String endFormatted =
                            "${_endDate.toString().split(' ')[0]} $_selectedCheckoutTime";

                        final tempOrder = Order(
                          id: 0,
                          itemType: 'App\\Models\\Room',
                          itemId: widget.roomId ?? 1,
                          status: 'pending',
                          details:
                              "${widget.roomName} ($totalDays ${context.tr('days')})",
                          price: totalPrice,
                          // نرسل السعر الإجمالي
                          startDate: startFormatted,
                          endDate: endFormatted,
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
                  minimumSize: const Size(double.infinity, 60),
                  backgroundColor: theme.primaryColor,
                  disabledBackgroundColor: Colors.grey.shade400,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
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
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ودجت لبناء سطور الملخص
  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ودجت بناء أقسام اختيار الوقت
  Widget _buildTimeSection(BuildContext context, String title, bool isCheckin) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text(
            title,
            style: theme.textTheme.displayLarge?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 45,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            itemCount: _times.length,
            itemBuilder: (context, index) {
              String time = _times[index];
              bool isSelected = isCheckin
                  ? _selectedCheckinTime == time
                  : _selectedCheckoutTime == time;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: ChoiceChip(
                  label: Text(time),
                  selected: isSelected,
                  onSelected: (selected) => setState(
                    () => isCheckin
                        ? _selectedCheckinTime = selected ? time : null
                        : _selectedCheckoutTime = selected ? time : null,
                  ),
                  selectedColor: theme.primaryColor,
                  backgroundColor: theme.cardColor,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : theme.textTheme.bodyMedium?.color,
                  ),
                  showCheckmark: false,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
