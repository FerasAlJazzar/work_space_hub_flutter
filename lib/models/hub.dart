class Hub {
  int? id;
  String? email;
  String? name;
  String? location;
  String? description;
  String? mobile;
  String? image;
  String? coverImage;
  String? intervalType;

  Hub({
    this.id,
    this.email,
    this.name,
    this.location,
    this.description,
    this.mobile,
    this.image,
    this.coverImage,
    this.intervalType,
  });

  Hub.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int ? json['id'] : int.tryParse(json['id'].toString());
    email = json['email']?.toString();
    name = json['name']?.toString();
    location = json['location']?.toString();
    description = json['description']?.toString();
    mobile = json['mobile']?.toString();
    image = json['image']?.toString();
    coverImage = json['cover_image']?.toString();
    intervalType = json['interval_type']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['email'] = email;
    data['name'] = name;
    data['location'] = location;
    data['description'] = description;
    data['mobile'] = mobile;
    data['image'] = image;
    data['cover_image'] = coverImage;
    data['interval_type'] = intervalType;
    return data;
  }
}