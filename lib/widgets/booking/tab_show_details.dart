import 'package:flutter/material.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';

class WorkSpaceDetails extends StatefulWidget {
  final String description;
  final String location;

  const WorkSpaceDetails({
    super.key,
    required this.description,
    required this.location,
  });

  @override
  State<WorkSpaceDetails> createState() => _WorkSpaceDetailsState();
}

class _WorkSpaceDetailsState extends State<WorkSpaceDetails> {
  bool isExpanded = false;

  final List<Map<String, dynamic>> amenities = [
    {'name': 'amenity_it_support', 'icon': Icons.support_agent},
    {'name': 'amenity_wifi', 'icon': Icons.wifi},
    {'name': 'amenity_meeting_rooms', 'icon': Icons.groups_outlined},
    {'name': 'amenity_cafeteria', 'icon': Icons.local_cafe_outlined},
    {'name': 'amenity_gym', 'icon': Icons.fitness_center},
    {'name': 'amenity_security', 'icon': Icons.security},
    {'name': 'amenity_parking', 'icon': Icons.local_parking},
    {'name': 'amenity_printing', 'icon': Icons.print_outlined},
    {'name': 'amenity_lounge', 'icon': Icons.chair_outlined},
    {'name': 'amenity_staff', 'icon': Icons.badge_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          context.tr('about_space_title'),
          style: theme.textTheme.displayLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'avenir-heavy',
          ),
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              child: Text(
                widget.description,
                maxLines: isExpanded ? 100 : 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  color: theme.hintColor,
                  height: 1.6,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => isExpanded = !isExpanded),
              child: Text(
                isExpanded ? context.tr('read_less') : context.tr('read_more'),
                style: TextStyle(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.bold,
                  height: 2.5,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),
        Divider(color: theme.dividerColor),
        const SizedBox(height: 24),

        Text(
          context.tr('location_title'),
          style: theme.textTheme.displayLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'avenir-heavy',
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(Icons.location_on_outlined, color: theme.primaryColor, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.location,
                style: TextStyle(color: theme.hintColor, fontSize: 14),
              ),
            ),
          ],
        ),

        const SizedBox(height: 30),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.tr('amenities_title'),
              style: theme.textTheme.displayLarge?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'avenir-heavy',
              ),
            ),
            TextButton(
              onPressed: () => _showAllAmenitiesSheet(context),
              child: Text(
                context.tr('view_all_btn'),
                style: TextStyle(color: theme.primaryColor),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 4,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 3.2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            return _buildAmenityItem(context, amenities[index]);
          },
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildAmenityItem(BuildContext context, Map<String, dynamic> amenity) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(amenity['icon'], size: 20, color: theme.primaryColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.tr(amenity['name']),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: theme.textTheme.displayLarge?.color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showAllAmenitiesSheet(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          expand: false,
          builder: (_, controller) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50, height: 5,
                      decoration: BoxDecoration(
                        color: theme.dividerColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    context.tr('all_amenities_title'),
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.separated(
                      controller: controller,
                      itemCount: amenities.length,
                      separatorBuilder: (_, __) => Divider(color: theme.dividerColor, height: 1),
                      itemBuilder: (context, index) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(amenities[index]['icon'], color: theme.primaryColor, size: 22),
                          ),
                          title: Text(
                            context.tr(amenities[index]['name']),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}