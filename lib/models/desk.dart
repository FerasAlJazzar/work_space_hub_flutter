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
    id = json['id'] is int ? json['id'] : int.parse(json['id'].toString());

    name = json['name']?.toString() ?? "";
    deskCode = json['desk_code']?.toString() ?? "";
    description = json['description']?.toString() ?? "";

    price = json['price'] is int
        ? json['price']
        : int.parse((json['price'] ?? 0).toString());

    if (json['status'] is bool) {
      status = json['status'];
    } else {
      status =
          json['status'].toString() == "1" ||
          json['status'].toString() == "true";
    }

    image = json['image']?.toString() ?? "";

    deskTypeId = json['desk_type_id'] is int
        ? json['desk_type_id']
        : int.parse((json['desk_type_id'] ?? 0).toString());

    if (json['size'] != null) {
      size = json['size'] is int
          ? json['size']
          : int.parse(json['size'].toString());
    } else {
      size = null;
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['id'] = id;
    data['desk_code'] = deskCode;
    data['price'] = price;
    data['status'] = status;
    data['description'] = description;
    data['image'] = image;
    data['desk_type_id'] = deskTypeId;
    data['size'] = size;
    return data;
  }
}
