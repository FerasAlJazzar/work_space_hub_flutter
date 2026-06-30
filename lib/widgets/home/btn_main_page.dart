import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../workspace/workspace_widget.dart';
import '../workspace/belongs_to_workspace.dart';
import 'main_page_build_user_info.dart';
import '../../api/api_controller.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final TextEditingController _searchController = TextEditingController();
  late Future<List<dynamic>> _allModelsFuture;

  @override
  void initState() {
    super.initState();
    _allModelsFuture = ApiController().getAllModels();

    // 🔥 هاد هو السر! أول ما تكتب حرف، الصفحة بتعمل setState وبتبعت النص الجديد للويدجتات تحت
    _searchController.addListener(() {
      if (mounted) {
        setState(() {
          // هيك القيمة بتوصل لـ WorkspacesWidget و BelongsToWorkSpace فوراً
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    setState(() {
      _searchController.clear();
      _allModelsFuture = ApiController().getAllModels();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      // تأكد إن الكيبورد ما يخرب التصميم
      resizeToAvoidBottomInset: false,
      body: RefreshIndicator(
        color: theme.primaryColor,
        onRefresh: _onRefresh,
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          children: [
            // 1. المربع البنفسجي (بمرر له الـ controller)
            buildUserInfo(context, _searchController),

            const SizedBox(height: 10),

            _buildSectionTitle(context, 'find_perfect_space'),

            // 2. قسم الهبات الأفقية (رح يتفلتر لحظياً بفضل الـ listener)
            WorkspacesWidget(searchQuery: _searchController.text),

            const SizedBox(height: 15),

            _buildSectionTitle(context, 'explore_around'),

            // 3. قسم المكاتب الرأسية (رح يتفلتر لحظياً)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              child: BelongsToWorkSpace(
                future: _allModelsFuture,
                searchQuery: _searchController.text,
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String titleKey) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Text(
        context.tr(titleKey),
        style: Theme.of(context).textTheme.displayLarge?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
        ),
      ),
    );
  }
}