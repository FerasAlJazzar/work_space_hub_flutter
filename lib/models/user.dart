class User {
  int? id;
  String? name;
  String? nickname;
  String? email;
  String? phone;
  String? gender;
  String? birthdate;
  String? imageUrl;
  String? image;
  String? token;
  String? password;
  String? passwordConfirmation;

  User({
    this.id,
    this.name,
    this.nickname,
    this.email,
    this.phone,
    this.gender,
    this.birthdate,
    this.imageUrl,
    this.image,
    this.token,
    this.password,
    this.passwordConfirmation,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    nickname = json['nickname'];
    email = json['email'];
    phone = json['phone'];
    gender = json['gender'];
    birthdate = json['birthdate'];
    imageUrl = json['image_url'];
    image = json['image'];
    token = json['token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['nickname'] = nickname;
    data['email'] = email;
    data['phone'] = phone;
    data['gender'] = gender;
    data['birthdate'] = birthdate;
    data['image_url'] = imageUrl;
    data['image'] = image;
    data['token'] = token;
    return data;
  }
}
