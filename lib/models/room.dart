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
    id = json['id'] is int ? json['id'] : int.parse(json['id'].toString());

    roomNumber = json['room_number']?.toString() ?? "";
    name = json['name']?.toString() ?? "";
    description = json['description']?.toString() ?? "";

    size = json['size'] is int
        ? json['size']
        : int.parse((json['size'] ?? 0).toString());

    if (json['status'] is bool) {
      status = json['status'];
    } else {
      status =
          json['status'].toString() == "1" ||
          json['status'].toString() == "true";
    }

    price = json['price'] is int
        ? json['price']
        : int.parse((json['price'] ?? 0).toString());

    image = json['image']?.toString() ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['room_number'] = roomNumber;
    data['name'] = name;
    data['description'] = description;
    data['size'] = size;
    data['status'] = status;
    data['price'] = price;
    data['image'] = image;
    return data;
  }
}
