import 'package:work_space_hub/models/room.dart';
import 'desk.dart';
import 'hub.dart';
import 'meeting_room.dart'; // تأكد من وجود هذا الملف

class Order {
  late int id;
  late String itemType;
  late int itemId;
  late String status;
  late String details;
  late double price;
  late String startDate;
  late String endDate;
  int? rentTypeId;
  late int hubId;
  late dynamic item;
  late dynamic hub;

  Order({
    required this.id,
    required this.itemType,
    required this.itemId,
    required this.status,
    required this.details,
    required this.price,
    required this.startDate,
    required this.endDate,
    this.hubId = 0,
    this.rentTypeId,
    this.item,
    this.hub,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    // دالة مساعدة لتحويل القيم إلى int بشكل آمن جداً
    int safeInt(dynamic value, {int defaultValue = 0}) {
      if (value == null) return defaultValue;
      if (value is int) return value;
      return int.tryParse(value.toString()) ?? defaultValue;
    }

    // دالة مساعدة لتحويل القيم إلى double بشكل آمن
    double safeDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    return Order(
      id: safeInt(json['id']),
      itemType: json['item_type']?.toString() ?? "",
      itemId: safeInt(json['item_id']),
      status: json['status']?.toString() ?? "pending",
      details: json['details']?.toString() ?? "",
      price: safeDouble(json['price']),
      startDate: json['start_date']?.toString() ?? "",
      endDate:
          json['end_date']?.toString() ?? json['endDate']?.toString() ?? "",
      hubId: safeInt(json['hub_id']),
      rentTypeId: json['rent_type_id'] != null
          ? int.tryParse(json['rent_type_id'].toString())
          : null,
      // تمرير نوع العنصر والبيانات للدالة المعدلة أدناه
      item: _parseItem(json['item_type']?.toString() ?? "", json['item']),
      hub: json['hub'] != null ? Hub.fromJson(json['hub']) : null,
    );
  }

  static dynamic _parseItem(String itemType, dynamic itemJson) {
    if (itemJson == null || itemJson is! Map<String, dynamic>) return itemJson;

    // تحويل النوع لنص صغير (lowercase) لضمان التطابق مع رد السيرفر
    String type = itemType.toLowerCase();

    try {
      if (type.contains('room') && !type.contains('meeting')) {
        return Room.fromJson(itemJson);
      } else if (type.contains('desk')) {
        return Desk.fromJson(itemJson);
      } else if (type.contains('meeting')) {
        return MeetingRoom.fromJson(itemJson);
      }
    } catch (e) {
      print("Error parsing item in Order Model: $e");
    }

    return itemJson; // إرجاع الـ Map كما هي إذا فشل التحويل لكلاس معين
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'item_type': itemType,
      'item_id': itemId,
      'status': status,
      'details': details,
      'price': price,
      'start_date': startDate,
      'end_date': endDate,
      'hub_id': hubId,
      'rent_type_id': rentTypeId,
    };
  }
}

// --- كلاس Room المعدل ---
class Room {
  late int id;
  late String roomNumber;
  late String name;
  late String description;
  late int size;
  late bool status;
  late int price;
  late String image;

  Room(
    this.id,
    this.roomNumber,
    this.name,
    this.size,
    this.status,
    this.price,
    this.image,
    this.description,
  );

  Room.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int
        ? json['id']
        : (int.tryParse(json['id'].toString()) ?? 0);
    roomNumber =
        json['room_number']?.toString() ?? json['number']?.toString() ?? "";
    name = json['name']?.toString() ?? json['room_name']?.toString() ?? "";
    description = json['description']?.toString() ?? "";
    size = int.tryParse(json['size']?.toString() ?? "0") ?? 0;

    // معالجة حالة الـ status سواء كانت 1/0 أو true/false
    var s = json['status'];
    status =
        (s == true || s == 1 || s.toString() == "1" || s.toString() == "true");

    price = int.tryParse(json['price']?.toString() ?? "0") ?? 0;
    image = json['image']?.toString() ?? "";
  }
}

// --- كلاس Desk المعدل ---
class Desk {
  late String name;
  late int id;
  late String deskCode;
  late String description;
  late int price;
  late bool status;
  late String image;
  late int deskTypeId;
  int? size;

  Desk(
    this.id,
    this.deskCode,
    this.price,
    this.status,
    this.image,
    this.deskTypeId,
    this.size,
    this.name,
    this.description,
  );

  Desk.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int
        ? json['id']
        : (int.tryParse(json['id'].toString()) ?? 0);
    name = json['name']?.toString() ?? "";
    deskCode = json['desk_code']?.toString() ?? "";
    description = json['description']?.toString() ?? "";
    price = int.tryParse(json['price']?.toString() ?? "0") ?? 0;

    var s = json['status'];
    status =
        (s == true || s == 1 || s.toString() == "1" || s.toString() == "true");

    image = json['image']?.toString() ?? "";
    deskTypeId = int.tryParse(json['desk_type_id']?.toString() ?? "0") ?? 0;
    size = json['size'] != null ? int.tryParse(json['size'].toString()) : null;
  }
}
