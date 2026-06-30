import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import '../../api/api_controller.dart';
import '../../models/order.dart';
import '../../storage_local/shared_preferences_controller.dart';

class StripeService {
  static String secretKey =
      "sk_test_51TCEl1RklmGXyhLm4xyNGnbadtXwdrJ4z9kKP9EULhM5xCf8KWWbJ3pu702oMzgdRIviHOBFTtCLIHERbv3RlWtr00KEyRqBgo";

  static Future<void> makePayment(
    BuildContext context,
    String amount, {
    String currency = 'ILS',
    required Map<String, dynamic> bookingData,
  }) async {
    try {
      debugPrint(
        "--- [STRIPE LOG] 1. بدأت العملية للمبلغ: $amount $currency ---",
      );

      Map<String, dynamic>? paymentIntent = await _createPaymentIntent(
        amount,
        currency,
      );

      if (paymentIntent == null) {
        debugPrint("--- [STRIPE LOG] خطأ: الـ Payment Intent فارغ ---");
        return;
      }

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntent['client_secret'],
          style: ThemeMode.light,
          merchantDisplayName: 'Work Space HUB',
        ),
      );

      await _displayPaymentSheet(context, bookingData);
    } catch (e) {
      debugPrint("--- [STRIPE LOG] خطأ غير متوقع: $e ---");
    }
  }

  static Future<void> _displayPaymentSheet(
    BuildContext context,
    Map<String, dynamic> bookingData,
  ) async {
    try {
      await Stripe.instance.presentPaymentSheet();
      debugPrint("--- [STRIPE LOG] 5. تم الدفع بنجاح في سترايب! ---");

      // الانتقال لمعالجة الحفظ المحلي والمزامنة
      await _handleOrderStorage(context, bookingData);
    } on StripeException catch (e) {
      if (e.error.code == FailureCode.Canceled) {
        debugPrint("--- [STRIPE LOG] تم إلغاء العملية من قبل المستخدم ---");
      } else {
        debugPrint(
          "--- [STRIPE LOG] خطأ أثناء عرض النافذة: ${e.error.localizedMessage} ---",
        );
      }
    }
  }

  static Future<void> _handleOrderStorage(
    BuildContext context,
    Map<String, dynamic> bookingData,
  ) async {
    try {
      // تجهيز البيانات بشكل يتوافق تماماً مع الـ Order Model
      // لضمان ظهور السعر والصورة والاسم بشكل صحيح
      Map<String, dynamic> localData = {
        "id": 0,
        "status": "paid", // لضمان الظهور في تبويب الـ Ongoing
        "price": double.parse(bookingData['amount'].toString()),
        "start_date": bookingData['start_date'],
        "end_date": bookingData['end_date'],
        "item": {
          "name": bookingData['item_name'] ?? "Workspace",
          "image": bookingData['item_image'] ?? "",
        },
      };

      // 1. الحفظ المحلي باستخدام الـ Controller
      await SharedPrefController().saveBookingLocally(localData);
      debugPrint("--- [STRIPE LOG] تم الحفظ المحلي بنجاح (بيانات كاملة) ---");

      // 2. محاولة المزامنة مع السيرفر
      debugPrint("--- [STRIPE LOG] جاري محاولة المزامنة مع السيرفر... ---");
      final apiController = ApiController();

      bool isStored = await apiController.storeOrder(
        itemId: int.parse(bookingData['item_id'].toString()),
        itemType: bookingData['item_type'].toString(),
        startDate: bookingData['start_date'].toString(),
        endDate: bookingData['end_date'].toString(),
        price: double.parse(bookingData['amount'].toString()),
        hubId: int.parse(bookingData['hub_id'].toString()),
        details: bookingData['details'] ?? "Booking from App",
      );

      if (isStored) {
        debugPrint("--- [STRIPE LOG] تم المزامنة مع السيرفر بنجاح! ---");
        List<Order> orders = await apiController.myOrders('ongoing');
        _navigateToSuccess(context, orders.isNotEmpty ? orders.first : null);
      } else {
        debugPrint(
          "--- [STRIPE LOG] فشل السيرفر ولكن البيانات بقيت محلياً ---",
        );
        _navigateToSuccess(context, null);
      }
    } catch (e) {
      debugPrint("--- [STRIPE LOG] خطأ أثناء المزامنة: $e ---");
      _navigateToSuccess(context, null);
    }
  }

  static void _navigateToSuccess(BuildContext context, Order? order) {
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/book_space_Payment_Completed',
        (route) => false,
        arguments: order,
      );
    }
  }

  static _createPaymentIntent(String amount, String currency) async {
    try {
      Map<String, dynamic> body = {
        'amount': _calculateAmount(amount),
        'currency': currency.toLowerCase(),
        'payment_method_types[]': 'card',
      };

      var response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization': 'Bearer $secretKey',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

      return response.statusCode == 200 ? jsonDecode(response.body) : null;
    } catch (err) {
      return null;
    }
  }

  static String _calculateAmount(String amount) {
    final calculatedAmount = (double.parse(amount) * 100).toInt();
    return calculatedAmount.toString();
  }
}
