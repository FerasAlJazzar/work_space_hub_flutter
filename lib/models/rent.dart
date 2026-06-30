import 'package:work_space_hub/models/room.dart';
import 'desk.dart';
import 'meeting_room.dart';

class Rent {
  late int id;
  late String itemType;
  late int itemId;
  late String status;
  late String details;
  String? response;
  late int price;
  late String startDate;
  late String endDate;
  late int rentTypeId;
  late dynamic item;

  Rent(
    this.id,
    this.itemType,
    this.itemId,
    this.status,
    this.details,
    this.response,
    this.price,
    this.startDate,
    this.endDate,
    this.rentTypeId,
    this.item,
  );

  Rent.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int ? json['id'] : int.parse(json['id'].toString());
    itemType = json['item_type']?.toString() ?? "";
    itemId = json['item_id'] is int
        ? json['item_id']
        : int.parse(json['item_id'].toString());
    status = json['status']?.toString() ?? "";
    details = json['details']?.toString() ?? "";
    response = json['response']?.toString();
    price = json['price'] is int
        ? json['price']
        : int.parse((json['price'] ?? 0).toString());
    startDate = json['start_date']?.toString() ?? "";
    endDate = json['end_date']?.toString() ?? "";
    rentTypeId = json['rent_type_id'] is int
        ? json['rent_type_id']
        : int.parse((json['rent_type_id'] ?? 0).toString());

    item = _parseItem(itemType, json['item']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['item_type'] = itemType;
    data['item_id'] = itemId;
    data['status'] = status;
    data['details'] = details;
    data['response'] = response;
    data['price'] = price;
    data['start_date'] = startDate;
    data['end_date'] = endDate;
    data['rent_type_id'] = rentTypeId;
    if (item != null) {
      data['item'] = item!.toJson();
    }
    return data;
  }

  static dynamic _parseItem(String itemType, dynamic itemJson) {
    if (itemJson == null) return null;
    switch (itemType) {
      case 'App\\Models\\Room':
        return Room.fromJson(itemJson);
      case 'App\\Models\\Desk':
        return Desk.fromJson(itemJson);
      case 'App\\Models\\MeetingRoom':
        return MeetingRoom.fromJson(itemJson);
      default:
        return itemJson;
    }
  }
}
