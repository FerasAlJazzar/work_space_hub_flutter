import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../../api/api_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../storage_local/shared_preferences_controller.dart';

class SettingsPersonalInformation extends StatefulWidget {
  const SettingsPersonalInformation({super.key});

  @override
  State<SettingsPersonalInformation> createState() =>
      _SettingsPersonalInformationState();
}

enum Gender { male, female }

class _SettingsPersonalInformationState
    extends State<SettingsPersonalInformation> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController nicknameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController birthdateController = TextEditingController();

  Gender? selectedGender = Gender.male;
  DateTime? selectedDate;
  File? _avatarImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    var user = SharedPrefController().getUser();
    firstNameController.text = user.name ?? '';
    emailController.text = user.email ?? '';
    nicknameController.text = user.nickname ?? '';
    birthdateController.text = user.birthdate ?? '';

    String phone = user.phone ?? '';
    if (phone.startsWith('+9705')) {
      mobileController.text = phone.replaceFirst('+9705', '');
    } else {
      mobileController.text = phone;
    }

    setState(() {
      selectedGender = (user.gender == "F") ? Gender.female : Gender.male;
    });
  }

  @override
  void dispose() {
    firstNameController.dispose();
    nicknameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    birthdateController.dispose();
    super.dispose();
  }

  void _performSave() {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    if (nicknameController.text.trim().isEmpty) {
      _showError(isAr ? "الرجاء إدخال اسم مستعار" : "Please enter a nickname");
      return;
    }

    String rawDigits = mobileController.text.trim();
    if (rawDigits.length != 8 || !RegExp(r'^\d{8}$').hasMatch(rawDigits)) {
      _showError(
        isAr ? "يجب إدخال 8 أرقام للجوال" : "Enter 8 digits for mobile",
      );
      return;
    }

    String fullPhoneForServer = "+9705$rawDigits";
    _saveToServer(fullPhoneForServer);
  }

  void _saveToServer(String phoneForServer) async {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    setState(() => _isLoading = true);

    String genderValue = selectedGender == Gender.male ? "M" : "F";

    try {
      bool success = await ApiController().completeProfile(
        name: firstNameController.text.trim(),
        nickname: nicknameController.text.trim(),
        phone: phoneForServer,
        birthdate: birthdateController.text,
        gender: genderValue,
        image: _avatarImage,
      );

      if (success) {
        _showSuccess(
          isAr ? "تم حفظ التغييرات بنجاح" : "Changes saved successfully",
        );
        Future.delayed(
          const Duration(seconds: 1),
          () => Navigator.pop(context),
        );
      } else {
        _showError(isAr ? "فشل تحديث البيانات" : "Failed to update profile");
      }
    } catch (e) {
      _showError(isAr ? "خطأ في الاتصال" : "Connection error");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0.0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.black26,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildProfileHeader(theme, isDark),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                _buildModernTextField(
                  context: context,
                  controller: firstNameController,
                  label: isAr ? "الاسم الحقيقي" : "Real Name",
                  icon: Icons.person_outline,
                  readOnly: true,
                  isAr: isAr,
                ),
                const SizedBox(height: 25),

                _buildModernTextField(
                  context: context,
                  controller: nicknameController,
                  label: isAr ? "الاسم المستعار" : "Nickname",
                  icon: Icons.alternate_email,
                  isAr: isAr,
                ),
                const SizedBox(height: 25),

                _buildModernTextField(
                  context: context,
                  controller: mobileController,
                  label: context.tr('mobile_label'),
                  hint: "XXXXXXXX",
                  prefixText: "+9705 ",
                  icon: Icons.phone_android_outlined,
                  keyboardType: TextInputType.number,
                  maxLength: 8,
                  isAr: isAr,
                ),
                const SizedBox(height: 25),

                _buildModernTextField(
                  context: context,
                  controller: emailController,
                  label: context.tr('email_label'),
                  icon: Icons.email_outlined,
                  readOnly: true,
                  isAr: isAr,
                ),
                const SizedBox(height: 35),

                Align(
                  alignment: isAr
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Text(
                    " ${context.tr('gender_label')}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: theme.hintColor,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    _buildGenderOption(
                      context,
                      Gender.male,
                      context.tr('male'),
                      Icons.male,
                      isAr,
                    ),
                    const SizedBox(width: 15),
                    _buildGenderOption(
                      context,
                      Gender.female,
                      context.tr('female'),
                      Icons.female,
                      isAr,
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                InkWell(
                  onTap: () => _selectDate(context),
                  child: _buildModernTextField(
                    context: context,
                    controller: birthdateController,
                    readOnly: true,
                    enabled: false,
                    isAr: isAr,
                    label: context.tr('birthdate_label'),
                    icon: Icons.calendar_today_outlined,
                  ),
                ),
                const SizedBox(height: 50),
                _buildSaveButton(isDark, isAr),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(ThemeData theme, bool isDark) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 220,
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(50),
              bottomRight: Radius.circular(50),
            ),
          ),
        ),
        Column(
          children: [
            const SizedBox(height: 60),
            GestureDetector(
              onTap: _showImageSourceBottomSheet,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: CircleAvatar(
                      radius: 55,
                      backgroundColor: theme.cardColor,
                      backgroundImage: _avatarImage != null
                          ? FileImage(_avatarImage!)
                          : const AssetImage('images/profile.png')
                                as ImageProvider,
                    ),
                  ),
                  const Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.camera_alt,
                        color: AppTheme.primaryColor,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildModernTextField({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool isAr,
    TextEditingController? controller,
    String? hint,
    String? prefixText,
    bool enabled = true,
    bool readOnly = false,
    int? maxLength,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      enabled: enabled,
      readOnly: readOnly,
      maxLength: maxLength,
      keyboardType: keyboardType,
      style: theme.textTheme.bodyMedium?.copyWith(
        fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
      ),
      decoration: InputDecoration(
        counterText: "",
        labelText: label,
        labelStyle: TextStyle(
          color: theme.hintColor,
          fontWeight: FontWeight.w500,
        ),
        hintText: hint,
        prefixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 12),
            Icon(icon, color: AppTheme.primaryColor, size: 22),
            if (prefixText != null) ...[
              const SizedBox(width: 8),
              Text(
                prefixText,
                style: TextStyle(
                  color: theme.hintColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
            const SizedBox(width: 8),
          ],
        ),
        filled: true,
        fillColor: theme.cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: AppTheme.primaryColor,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildGenderOption(
    BuildContext context,
    Gender gender,
    String title,
    IconData icon,
    bool isAr,
  ) {
    final theme = Theme.of(context);
    bool isSelected = selectedGender == gender;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedGender = gender),
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryColor : theme.cardColor,
            borderRadius: BorderRadius.circular(15),
            border: isSelected ? null : Border.all(color: theme.dividerColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : theme.hintColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : theme.hintColor,
                  fontWeight: FontWeight.bold,
                  fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton(bool isDark, bool isAr) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _performSave,
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                context.tr('save_changes_btn'),
                style: TextStyle(
                  fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          height: 380,
          padding: const EdgeInsets.all(10),
          child: SfDateRangePicker(
            selectionColor: AppTheme.primaryColor,
            onSelectionChanged: (args) {
              if (args.value is DateTime) {
                setState(() {
                  selectedDate = args.value;
                  birthdateController.text = DateFormat(
                    'yyyy/MM/dd',
                  ).format(selectedDate!);
                });
                Navigator.pop(context);
              }
            },
          ),
        ),
      ),
    );
  }

  void _showImageSourceBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera),
              title: Text(context.tr('take_photo')),
              onTap: () => _getImage(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(context.tr('choose_gallery')),
              onTap: () => _getImage(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  void _getImage(ImageSource source) async {
    Navigator.pop(context);
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() => _avatarImage = File(pickedFile.path));
    }
  }
}
