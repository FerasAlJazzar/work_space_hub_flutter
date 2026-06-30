import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import '../../api/api_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../models/hub.dart';
import '../shimmer/shimmer_image.dart';
import 'build_no_data_text.dart';
import 'show_workspace_page.dart';

class HubsSection extends StatefulWidget {
  const HubsSection({super.key});

  @override
  State<HubsSection> createState() => _HubsSectionState();
}

class _HubsSectionState extends State<HubsSection> {
  late Future<List<dynamic>> _hubsFuture;

  @override
  void initState() {
    super.initState();
    _hubsFuture = ApiController().hubs();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return SizedBox(
      height: 230,
      child: FutureBuilder<List<dynamic>>(
        future: _hubsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
              itemBuilder: (context, index) => const Padding(
                padding: EdgeInsetsDirectional.only(end: 16),
                child: SizedBox(width: 280, child: ShimmerImage()),
              ),
            );
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) {
                Hub hub = Hub.fromJson(snapshot.data![index]);
                return _buildHubCard(context, hub, isAr);
              },
            );
          } else {
            return buildNoDataText(context: context);
          }
        },
      ),
    );
  }

  Widget _buildHubCard(BuildContext context, Hub hub, bool isAr) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ShowWorkSpacePage(hub: hub)),
        );
      },
      child: Container(
        width: 280,
        margin: const EdgeInsetsDirectional.only(end: 16, bottom: 10, top: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: theme.cardColor,
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black26
                  : AppTheme.primaryColor.withAlpha(30),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: (hub.coverImage != null && hub.coverImage!.isNotEmpty)
                    ? CachedNetworkImage(
                  imageUrl: hub.coverImage!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const ShimmerImage(),
                  errorWidget: (context, url, error) => Image.asset(
                    'images/background.png',
                    fit: BoxFit.cover,
                  ),
                )
                    : Image.asset('images/background.png', fit: BoxFit.cover),
              ),
            ),

            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.3, 1.0],
                    colors: [
                      Colors.transparent,
                      Colors.black.withAlpha(200),
                    ],
                  ),
                ),
              ),
            ),

            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hub.name ?? "Unknown Hub",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: AppTheme.primaryColor,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          hub.location ?? "No Location",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white70,
                            fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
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