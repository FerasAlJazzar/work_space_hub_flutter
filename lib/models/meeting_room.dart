class MeetingRoom {
  late int id;
  late String name;
  late int size;
  late String description;
  late String info;
  late int price;
  late int duration;
  late String image;
  late bool status;

  MeetingRoom(
    this.id,
    this.name,
    this.size,
    this.info,
    this.price,
    this.duration,
    this.image,
    this.status,
    this.description,
  );

  MeetingRoom.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int ? json['id'] : int.parse(json['id'].toString());
    name = json['name']?.toString() ?? "";
    size = json['size'] is int
        ? json['size']
        : int.parse((json['size'] ?? 0).toString());
    description = json['description']?.toString() ?? "";
    info = json['info']?.toString() ?? "";

    price = json['hour_price'] is int
        ? json['hour_price']
        : int.parse((json['hour_price'] ?? 0).toString());

    duration = json['duration'] is int
        ? json['duration']
        : int.parse((json['duration'] ?? 0).toString());
    image = json['image']?.toString() ?? "";

    if (json['status'] is bool) {
      status = json['status'];
    } else {
      status =
          json['status'].toString() == "1" ||
          json['status'].toString() == "true";
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['size'] = size;
    data['info'] = info;
    data['description'] = description;
    data['hour_price'] = price;
    data['duration'] = duration;
    data['image'] = image;
    data['status'] = status;
    return data;
  }
}
