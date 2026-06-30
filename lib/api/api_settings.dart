class ApiSettings {
  // الرابط الأساسي للسيرفر المرفوع
  static const String _baseUrl = "https://work-space-hub-laravel.onrender.com/api/";
  static const String _mainUrl = "https://work-space-hub-laravel.onrender.com";

  // مسارات المصادقة
  static const String register = '${_baseUrl}auth/register';
  static const String login = '${_baseUrl}auth/login';
  static const String logout = '${_baseUrl}auth/logout';
  static const String resetPassword = '${_baseUrl}auth/reset-password';
  static const String completeProfile = '${_baseUrl}auth/completeProfile';

  // مسارات البيانات العامة
  static const String hubs = '${_baseUrl}hubs';
  static const String allModels = '${_baseUrl}all';
  static const String workSpaceCategory = '${_baseUrl}workSpaceCategory';
  static const String allForHub = '${_baseUrl}allForHub/{id}';

  // --- التعديلات المهمة هنا ---

  // عرض الحجوزات (المكاتب والغرف)
  static const String myOrders = '${_baseUrl}auth/order/myOrders?type={type}';

  // إنشاء حجز جديد (يجب استدعاء هذا الرابط عند الضغط على Book Now)
  static const String storeOrder = '${_baseUrl}auth/order/store';

  // تحديث حالة الحجز (بعد الدفع)
  static const String updateOrderStatus = '${_baseUrl}auth/order/update-status/{id}';

  // عرض الإيجارات
  static const String myRents = '${_baseUrl}auth/rent/myRent?type={type}';

  // رابط الصور (يفضل وضعه هكذا لسهولة الاستخدام)
  static const String imageUrl = "$_mainUrl/";
}