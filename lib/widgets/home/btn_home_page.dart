import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../../api/api_controller.dart';
import '../workspace/belongs_to_workspace.dart';
import '../workspace/workspace_widget.dart';
import '../home/main_page_build_user_info.dart'; // تأكد من المسار الصحيح لاستدعاء الـ Header

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<int> _hubsCountFuture;
  late Future<int> _modelsCountFuture;
  late Future<List<dynamic>> _allModelsFuture;

  // الكنترولر الوحيد للبحث في هذه الصفحة
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadData() {
    final api = ApiController();
    _hubsCountFuture = api.allHubs();
    _modelsCountFuture = api.allIndex();
    _allModelsFuture = api.getAllModels();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RefreshIndicator(
      color: theme.primaryColor,
      onRefresh: () async {
        setState(() {
          _searchController.clear();
          _loadData();
        });
        await _allModelsFuture;
      },
      child: ListView(
        clipBehavior: Clip.none,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          // 1. استخدمنا الـ Header البنفسجي الأصلي ومررنا له الكنترولر
          // ✅ هيك بطل فيه "مربعين سيرش" وصار المربع البنفسجي هو اللي بيبحث
          buildUserInfo(context, _searchController),

          // ❌ حذفنا _buildSearchHeader القديمة اللي كانت عاملة زحمة

          // 2. قسم الـ Hubs
          _buildSectionTitle(
            context,
            future: _hubsCountFuture,
            titleKey: 'workspaces_title',
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: WorkspacesWidget(searchQuery: _searchController.text),
          ),

          const SizedBox(height: 10),

          // 3. قسم القوائم الشاملة
          _buildSectionTitle(
            context,
            future: _modelsCountFuture,
            titleKey: 'listings_title',
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: BelongsToWorkSpace(
              future: _allModelsFuture,
              searchQuery: _searchController.text,
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // دالة العنوان تبقى كما هي
  Widget _buildSectionTitle(
    BuildContext context, {
    required Future future,
    required String titleKey,
  }) {
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return FutureBuilder(
      future: future,
      builder: (context, snapshot) {
        String count = '0';
        if (snapshot.connectionState == ConnectionState.waiting) {
          count = '...';
        } else if (snapshot.hasData) {
          count = snapshot.data.toString();
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 25, 20, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${context.tr(titleKey)} ($count)',
                style: theme.textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
                  fontSize: 20,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  context.tr('view_all_btn'),
                  style: TextStyle(
                    color: theme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
