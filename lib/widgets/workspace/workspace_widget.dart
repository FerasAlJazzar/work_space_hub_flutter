import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../../api/api_controller.dart';
import '../../api/api_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../models/hub.dart';
import '../shimmer/shimmer_image.dart';
import 'build_no_data_text.dart';
import 'show_workspace_page.dart';

class WorkspacesWidget extends StatefulWidget {
  final String searchQuery;

  const WorkspacesWidget({super.key, this.searchQuery = ""});

  @override
  State<WorkspacesWidget> createState() => _WorkspacesWidgetState();
}

class _WorkspacesWidgetState extends State<WorkspacesWidget> {
  late Future<List<dynamic>> _hubsFuture;

  @override
  void initState() {
    super.initState();
    _hubsFuture = ApiController().hubs();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 20,
            vertical: 10,
          ),
          child: Text(
            context.tr('recommended_for_you'),
            style: theme.textTheme.displayLarge?.copyWith(
              fontSize: 18,
              fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
            ),
          ),
        ),
        SizedBox(
          height: 250.0,
          child: FutureBuilder<List<dynamic>>(
            future: _hubsFuture,
            builder: (context, snapshot) {
              if (snapshot.hasError)
                print("❌ API Error Hubs: ${snapshot.error}");

              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildShimmerLoading();
              } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                print("✅ Hubs Data Count: ${snapshot.data!.length}");

                final List<Hub> allHubs = snapshot.data!
                    .map((e) => Hub.fromJson(e))
                    .toList();

                final List<Hub> filteredHubs = allHubs.where((hub) {
                  final name = (hub.name ?? '').toLowerCase();
                  final query = widget.searchQuery.toLowerCase();
                  return name.contains(query);
                }).toList();

                if (filteredHubs.isEmpty) {
                  return buildNoDataText(
                    context: context,
                    message: context.tr('no_workspaces_found'),
                  );
                }

                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: filteredHubs.length,
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 15,
                  ),
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, index) =>
                      _buildWorkspaceCard(context, filteredHubs[index], isAr),
                );
              } else {
                return buildNoDataText(
                  context: context,
                  message: context.tr('no_workspaces_found'),
                );
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: 3,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 15),
      itemBuilder: (context, index) => Container(
        width: 200,
        margin: const EdgeInsetsDirectional.symmetric(
          horizontal: 8,
          vertical: 10,
        ),
        child: const ShimmerImage(height: 250),
      ),
    );
  }

  Widget _buildWorkspaceCard(BuildContext context, Hub hub, bool isAr) {
    final theme = Theme.of(context);
    String imageUrl = hub.coverImage ?? '';
    if (imageUrl.isNotEmpty && !imageUrl.startsWith('http')) {
      imageUrl = ApiSettings.imageUrl + imageUrl;
    }

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ShowWorkSpacePage(hub: hub)),
      ),
      child: Container(
        width: 200,
        margin: const EdgeInsetsDirectional.symmetric(
          horizontal: 8,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Image.asset(
                  'images/background.png',
                  fit: BoxFit.cover,
                  height: 140,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hub.name ?? '',
                    maxLines: 1,
                    style: theme.textTheme.displayLarge?.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: AppTheme.primaryColor,
                      ),
                      Expanded(
                        child: Text(
                          hub.location ?? '',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.hintColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
