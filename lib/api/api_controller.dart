import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../models/user.dart';
import '../models/hub.dart';
import '../models/meeting_room.dart';
import '../models/order.dart';
import '../models/work_space_category.dart';
import '../storage_local/shared_preferences_controller.dart';
import 'api_settings.dart';
import 'helpers.dart';

class ApiController with Helpers {
  // --- Headers ---
  Map<String, String> get _headers => {
    HttpHeaders.acceptHeader: 'application/json',
    'lang': SharedPrefController().langCode,
  };

  Map<String, String> get authHeaders => {
    HttpHeaders.acceptHeader: 'application/json',
    HttpHeaders.authorizationHeader: 'Bearer ${SharedPrefController().token}',
    'lang': SharedPrefController().langCode,
  };

  Map<String, String> get _authHeaders => authHeaders;

  // --- Auth Functions ---
  Future<bool> register(BuildContext context, {required User user}) async {
    final Uri uri = Uri.parse(ApiSettings.register);
    final response = await http.post(
      uri,
      headers: _headers,
      body: {
        'name': user.name,
        'email': user.email?.trim(),
        'password': user.password?.trim(),
        'password_confirmation': user.passwordConfirmation?.trim(),
      },
    );
    if (response.statusCode == 201) {
      showSnackBar(
        context: context,
        message: jsonDecode(response.body)['message'],
      );
      return true;
    } else {
      showSnackBar(
        context: context,
        message: jsonDecode(response.body)['message'] ?? 'error_occurred',
        error: true,
      );
    }
    return false;
  }

  Future<bool> login(
    BuildContext context, {
    required String email,
    required String password,
  }) async {
    final Uri uri = Uri.parse(ApiSettings.login);
    final response = await http.post(
      uri,
      headers: _headers,
      body: {'email': email.trim(), 'password': password.trim()},
    );

    if (response.statusCode == 200) {
      var jsonResponse = jsonDecode(response.body);
      User user = User.fromJson(jsonResponse['user']);
      user.token = jsonResponse['token'];
      await SharedPrefController().save(user);
      showSnackBar(context: context, message: jsonResponse['message']);
      return true;
    } else {
      showSnackBar(
        context: context,
        message: jsonDecode(response.body)['message'] ?? 'login_failed',
        error: true,
      );
    }
    return false;
  }

  Future<bool> completeProfile({
    required String name,
    required String nickname,
    required String phone,
    required String birthdate,
    required String gender,
    File? image,
  }) async {
    final Uri uri = Uri.parse(ApiSettings.completeProfile);
    var request = http.MultipartRequest('POST', uri);

    request.fields['name'] = name;
    request.fields['nickname'] = nickname;
    request.fields['phone'] = phone;
    request.fields['birthdate'] = birthdate;
    request.fields['gender'] = gender;
    request.headers.addAll(_authHeaders);

    if (image != null) {
      var file = await http.MultipartFile.fromPath('image', image.path);
      request.files.add(file);
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      var jsonResponse = jsonDecode(response.body);
      User user = SharedPrefController().getUser();
      user.name = jsonResponse['user']['name'] ?? name;
      user.nickname = jsonResponse['user']['nickname'] ?? nickname;
      user.imageUrl = jsonResponse['user']['image_url'] ?? user.imageUrl;
      user.phone = jsonResponse['user']['phone'] ?? phone;
      user.gender = jsonResponse['user']['gender'] ?? gender;
      user.birthdate = jsonResponse['user']['birthdate'] ?? birthdate;
      await SharedPrefController().save(user);
      return true;
    }
    return false;
  }

  Future<bool> logout() async {
    Uri uri = Uri.parse(ApiSettings.logout);
    var response = await http.get(uri, headers: _authHeaders);
    if (response.statusCode == 200 || response.statusCode == 401) {
      await SharedPrefController().logout();
      return true;
    }
    return false;
  }

  // --- Hubs Functions ---
  Future<List<Hub>> hubs() async {
    final Uri uri = Uri.parse(ApiSettings.hubs);
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      final dataJsonArray = (responseData['data'] as List?) ?? [];
      return dataJsonArray
          .map((jsonObject) => Hub.fromJson(jsonObject))
          .toList();
    }
    return [];
  }

  Future<int> allHubs() async {
    final Uri uri = Uri.parse(ApiSettings.hubs);
    try {
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['data'] != null) {
          return (responseData['data'] as List).length;
        }
      }
    } catch (e) {
      debugPrint("Error in allHubs: $e");
    }
    return 0;
  }

  // --- Models Functions ---
  Future<List<dynamic>> getAllModels() async {
    try {
      final Uri uri = Uri.parse(ApiSettings.allModels);
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body)['data'];
        final List<dynamic> allModels = [];

        if (responseData['rooms'] != null) {
          allModels.addAll(
            (responseData['rooms'] as List)
                .map((json) => Room.fromJson(json))
                .toList(),
          );
        }
        if (responseData['desks'] != null) {
          allModels.addAll(
            (responseData['desks'] as List)
                .map((json) => Desk.fromJson(json))
                .toList(),
          );
        }
        if (responseData['meetingRooms'] != null) {
          allModels.addAll(
            (responseData['meetingRooms'] as List)
                .map((json) => MeetingRoom.fromJson(json))
                .toList(),
          );
        }
        return allModels;
      }
    } catch (e) {
      debugPrint("Fatal Error in getAllModels: $e");
    }
    return [];
  }

  Future<int> allIndex() async {
    final Uri uri = Uri.parse(ApiSettings.allModels);
    try {
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['data'] != null &&
            responseData['data']['total'] != null) {
          return responseData['data']['total'];
        }
        final data = responseData['data'];
        int total = 0;
        if (data['rooms'] != null) total += (data['rooms'] as List).length;
        if (data['desks'] != null) total += (data['desks'] as List).length;
        if (data['meetingRooms'] != null) {
          total += (data['meetingRooms'] as List).length;
        }
        return total;
      }
    } catch (e) {
      debugPrint("Error in allIndex: $e");
    }
    return 0;
  }

  // --- Orders & Bookings ---

  // دالة لجلب الطلبات العادية
  Future<List<Order>> myOrders(String type) async {
    final url = ApiSettings.myOrders.replaceFirst('{type}', type);
    final response = await http.get(Uri.parse(url), headers: _authHeaders);
    if (response.statusCode == 200) {
      final list = (jsonDecode(response.body)['data'] as List?) ?? [];
      return list.map((jsonObject) => Order.fromJson(jsonObject)).toList();
    }
    return [];
  }

  // ✅ الدالة الناقصة التي سببت الخطأ (جلب الحجوزات المؤكدة)
  Future<List<Order>> myRents(String type) async {
    final url = ApiSettings.myRents.replaceFirst('{type}', type);
    final response = await http.get(Uri.parse(url), headers: _authHeaders);
    if (response.statusCode == 200) {
      final list = (jsonDecode(response.body)['data'] as List?) ?? [];
      return list.map((jsonObject) => Order.fromJson(jsonObject)).toList();
    }
    return [];
  }

  Future<bool> storeOrder({
    required int itemId,
    required String itemType,
    required String startDate,
    required String endDate,
    required double price,
    required int hubId,
    String details = "Booking from App",
  }) async {
    final Uri uri = Uri.parse(ApiSettings.storeOrder);
    try {
      final response = await http.post(
        uri,
        headers: _authHeaders,
        body: {
          'order_item_id': itemId.toString(),
          'order_item_type': itemType.toLowerCase(),
          'details': details,
          'start_date': startDate,
          'end_date': endDate,
          'hub_id': hubId.toString(),
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint("--- [API ERROR] storeOrder failed: $e ---");
      return false;
    }
  }

  Future<bool> confirmOrder(int orderId) async {
    final url = ApiSettings.updateOrderStatus.replaceFirst(
      '{id}',
      orderId.toString(),
    );
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: _authHeaders,
        body: {'status': 'confirmed'},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- Other Functions ---
  Future<bool> resetPassword(
    BuildContext context, {
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    final Uri uri = Uri.parse(ApiSettings.resetPassword);
    final response = await http.post(
      uri,
      headers: _headers,
      body: {
        'code': code.trim(),
        'password': password.trim(),
        'password_confirmation': passwordConfirmation.trim(),
      },
    );
    if (response.statusCode == 200) {
      showSnackBar(
        context: context,
        message: jsonDecode(response.body)['message'],
      );
      return true;
    } else {
      showSnackBar(
        context: context,
        message: jsonDecode(response.body)['message'] ?? 'error_occurred',
        error: true,
      );
      return false;
    }
  }

  Future<List<WorkSpaceCategory>> workSpaceCategory() async {
    final Uri uri = Uri.parse(ApiSettings.workSpaceCategory);
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      final list = (responseData['data'] as List<dynamic>?) ?? [];
      return list
          .map((jsonObject) => WorkSpaceCategory.fromJson(jsonObject))
          .toList();
    }
    return [];
  }
}
