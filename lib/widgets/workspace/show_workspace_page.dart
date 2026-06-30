import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart'; // استيراد الـ Extension
import '../../api/belongs_hub.dart';
import '../../core/theme/app_theme.dart';
import '../../models/hub.dart';
import '../booking/tab_show_details.dart';
import 'belongs_to_workspace.dart';

class ShowWorkSpacePage extends StatefulWidget {
  const ShowWorkSpacePage({super.key, required this.hub});

  final Hub hub;

  @override
  State<ShowWorkSpacePage> createState() => _ShowWorkSpacePageState();
}

class _ShowWorkSpacePageState extends State<ShowWorkSpacePage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late Hub hub;

  @override
  void initState() {
    super.initState();
    hub = widget.hub;
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.white.withValues(alpha: 0.9),
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.black,
                size: 18,
              ),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
              backgroundColor: Colors.white.withValues(alpha: 0.9),
              child: IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.share_outlined,
                  color: Colors.black,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
            child: SizedBox(
              height: 280,
              width: double.infinity,
              child: Image.asset('images/firstImage.png', fit: BoxFit.cover),
            ),
          ),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${hub.name}',
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 22,
                    fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 16,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '${hub.location}',
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: isArabic ? 'tajawal' : null,
                          color: isDark ? Colors.white70 : Colors.grey[600],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        hub.intervalType.toString(),
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          TabBar(
            controller: _tabController,
            labelColor: AppTheme.primaryColor,
            unselectedLabelColor: isDark ? Colors.white38 : Colors.grey,
            indicatorColor: AppTheme.primaryColor,
            indicatorWeight: 3,
            indicatorSize: TabBarIndicatorSize.label,
            dividerColor: Colors.transparent,
            labelStyle: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              fontFamily: isArabic ? 'tajawal' : 'avenir-heavy',
            ),
            tabs: [
              Tab(text: context.tr('tab_listings')),
              Tab(text: context.tr('tab_details')),
            ],
          ),

          Divider(height: 1, thickness: 1, color: theme.dividerColor),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                BelongsToWorkSpace(
                  future: ApiBelongsToHub().fetchRoomsDesksMeetingRoomsForHub(
                    hub.id.toString(),
                  ),
                ),
                WorkSpaceDetails(
                  description:
                      hub.description ?? context.tr('no_desc_available'),
                  location: hub.location ?? context.tr('no_loc_available'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
