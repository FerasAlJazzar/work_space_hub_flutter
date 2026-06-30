import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

enum PrefKeys {
  id,
  loggedIn,
  email,
  username,
  nickname,
  token,
  gender,
  themeMode,
  language,
  phone,
  birthdate,
  image,
  imageUrl,
  bookings, // مفتاح جديد لتخزين قائمة الحجوزات
}

class SharedPrefController {
  SharedPrefController._();

  late SharedPreferences _preferences;
  static SharedPrefController? _instance;

  factory SharedPrefController() {
    _instance ??= SharedPrefController._();
    return _instance!;
  }

  Future<void> initPreferences() async {
    _preferences = await SharedPreferences.getInstance();
  }

  Future<void> setThemeMode(int themeIndex) async {
    await _preferences.setInt(PrefKeys.themeMode.name, themeIndex);
  }

  int get themeModeIndex => _preferences.getInt(PrefKeys.themeMode.name) ?? 0;

  Future<void> setLanguage(String langCode) async {
    await _preferences.setString(PrefKeys.language.name, langCode);
  }

  String? get languageCode => _preferences.getString(PrefKeys.language.name);

  String get langCode => _preferences.getString(PrefKeys.language.name) ?? "ar";

  Future<void> save(User user) async {
    await _preferences.setBool(PrefKeys.loggedIn.name, true);
    await _preferences.setInt(PrefKeys.id.name, user.id ?? 0);
    await _preferences.setString(PrefKeys.username.name, user.name ?? "");
    await _preferences.setString(PrefKeys.nickname.name, user.nickname ?? "");
    await _preferences.setString(PrefKeys.email.name, user.email ?? "");
    await _preferences.setString(PrefKeys.gender.name, user.gender ?? "");
    await _preferences.setString(PrefKeys.phone.name, user.phone ?? "");
    await _preferences.setString(PrefKeys.birthdate.name, user.birthdate ?? "");

    // توحيد التعامل مع الصورة
    await _preferences.setString(PrefKeys.image.name, user.image ?? "");
    await _preferences.setString(PrefKeys.imageUrl.name, user.imageUrl ?? "");

    String rawToken = user.token ?? "";
    if (rawToken.isNotEmpty && rawToken.startsWith("Bearer ")) {
      rawToken = rawToken.replaceFirst("Bearer ", "");
    }
    if (rawToken.isNotEmpty) {
      await _preferences.setString(PrefKeys.token.name, rawToken);
    }
  }

  User getUser() {
    User user = User();
    user.id = _preferences.getInt(PrefKeys.id.name);
    user.name = _preferences.getString(PrefKeys.username.name);
    user.nickname = _preferences.getString(PrefKeys.nickname.name);
    user.email = _preferences.getString(PrefKeys.email.name);
    user.gender = _preferences.getString(PrefKeys.gender.name);
    user.phone = _preferences.getString(PrefKeys.phone.name);
    user.birthdate = _preferences.getString(PrefKeys.birthdate.name);
    user.image = _preferences.getString(PrefKeys.image.name);
    user.imageUrl = _preferences.getString(PrefKeys.imageUrl.name);
    user.token = _preferences.getString(PrefKeys.token.name);
    return user;
  }

  bool get loggedIn => _preferences.getBool(PrefKeys.loggedIn.name) ?? false;

  String get token => _preferences.getString(PrefKeys.token.name) ?? "";

  String get name => _preferences.getString(PrefKeys.username.name) ?? "Guest";

  String get nickname => _preferences.getString(PrefKeys.nickname.name) ?? "";

  String get image => _preferences.getString(PrefKeys.image.name) ?? "";

  String get imageUrl => _preferences.getString(PrefKeys.imageUrl.name) ?? "";

  T? getValue<T>(PrefKeys key) {
    return _preferences.get(key.name) as T?;
  }

  // --- دوال جديدة خاصة بالحجوزات المحلية ---

  /// حفظ حجز جديد في القائمة المحلية
  Future<void> saveBookingLocally(Map<String, dynamic> bookingData) async {
    List<String> bookings =
        _preferences.getStringList(PrefKeys.bookings.name) ?? [];
    bookings.add(jsonEncode(bookingData));
    await _preferences.setStringList(PrefKeys.bookings.name, bookings);
  }

  /// جلب جميع الحجوزات المخزنة محلياً
  List<Map<String, dynamic>> getLocalBookings() {
    List<String> bookingsJson =
        _preferences.getStringList(PrefKeys.bookings.name) ?? [];
    return bookingsJson
        .map((e) => jsonDecode(e) as Map<String, dynamic>)
        .toList();
  }

  /// مسح الحجوزات المحلية (مثلاً عند المزامنة الكاملة مع السيرفر)
  Future<void> clearLocalBookings() async {
    await _preferences.remove(PrefKeys.bookings.name);
  }

  // --- نهاية دوال الحجوزات ---

  Future<bool> logout() async {
    await _preferences.setBool(PrefKeys.loggedIn.name, false);
    await _preferences.remove(PrefKeys.token.name);
    await _preferences.remove(PrefKeys.username.name);
    await _preferences.remove(PrefKeys.nickname.name);
    await _preferences.remove(PrefKeys.email.name);
    await _preferences.remove(PrefKeys.phone.name);
    await _preferences.remove(PrefKeys.birthdate.name);
    await _preferences.remove(PrefKeys.image.name);
    await _preferences.remove(PrefKeys.imageUrl.name);
    // اختياري: هل تريد مسح الحجوزات عند تسجيل الخروج؟
    // إذا نعم، أضف السطر التالي:
    // await clearLocalBookings();
    return true;
  }

  Future<bool> clear() async {
    return await _preferences.clear();
  }
}
