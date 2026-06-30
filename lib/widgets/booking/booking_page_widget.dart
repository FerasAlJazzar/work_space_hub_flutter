import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:work_space_hub/api/api_settings.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import 'package:work_space_hub/storage_local/shared_preferences_controller.dart';
import '../../api/api_controller.dart';
import '../../models/order.dart';
import '../../models/meeting_room.dart';
import 'card_booking_on_going.dart';
import 'card_booking_pending.dart';
import 'card_booking_history.dart';

class BookingPageWidget extends StatefulWidget {
  final String? status;

  const BookingPageWidget({super.key, this.status});

  @override
  State<BookingPageWidget> createState() => _BookingPageWidgetState();
}

class _BookingPageWidgetState extends State<BookingPageWidget> {
  late Future<List<Order>> _ordersFuture;
  List<Order> _localOrders = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void didUpdateWidget(covariant BookingPageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) {
      _fetchData();
    }
  }

  Future<void> _fetchData() async {
    if (mounted) {
      setState(() {
        _ordersFuture = (widget.status == 'confirmed')
            ? ApiController().myRents("confirmed")
            : ApiController().myOrders(widget.status ?? "all");
      });

      await _loadLocalOrders();
    }
  }

  Future<void> _loadLocalOrders() async {
    List<Map<String, dynamic>> localBookings = SharedPrefController()
        .getLocalBookings();

    debugPrint(
      "--- [DEBUG] Total Local Bookings found: ${localBookings.length}",
    );

    List<Order> tempLocalList = [];

    if (localBookings.isNotEmpty) {
      for (var bookingData in localBookings) {
        try {
          final localOrder = Order.fromJson(bookingData);
          String orderStatus = (localOrder.status ?? '').toLowerCase();

          bool shouldShow = false;

          if ((widget.status == 'ongoing' || widget.status == 'confirmed') &&
              (orderStatus == 'paid' || orderStatus == 'confirmed')) {
            shouldShow = true;
          } else if (widget.status == 'pending' &&
              (orderStatus == 'pending' || orderStatus == 'unpaid')) {
            shouldShow = true;
          }

          if (shouldShow) {
            tempLocalList.add(localOrder);
          }
        } catch (e) {
          debugPrint("--- [DEBUG] Error parsing an order: $e");
        }
      }

      if (mounted) {
        setState(() {
          _localOrders = tempLocalList.reversed.toList();
        });
        debugPrint(
          "--- [DEBUG] Displaying ${_localOrders.length} local orders in ${widget.status}",
        );
      }
    } else {
      if (mounted) {
        setState(() => _localOrders = []);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RefreshIndicator(
      color: theme.primaryColor,
      onRefresh: _fetchData,
      child: FutureBuilder<List<Order>>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          List<Order> displayList = [];

          if (_localOrders.isNotEmpty) {
            displayList.addAll(_localOrders);
          }

          if (snapshot.hasData && snapshot.data != null) {
            displayList.addAll(snapshot.data!);

            final seenIds = <int>{};
            displayList = displayList.where((order) {
              return order.id == 0 || seenIds.add(order.id!);
            }).toList();

            if (widget.status == 'history') {
              displayList = snapshot.data!.where((order) {
                final endDate =
                    DateTime.tryParse(order.endDate.toString()) ??
                    DateTime.now();
                return endDate.isBefore(DateTime.now());
              }).toList();
            }
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              displayList.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError && displayList.isEmpty) {
            return _buildErrorState(snapshot.error.toString());
          }

          if (displayList.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            itemCount: displayList.length,
            itemBuilder: (context, index) {
              final order = displayList[index];
              return _buildBookingCard(context, order);
            },
          );
        },
      ),
    );
  }

  Widget _buildBookingCard(BuildContext context, Order order) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        Widget destination;
        String status = (order.status ?? '').toLowerCase();

        if (status == 'pending' || status == 'unpaid' || order.id == 0) {
          destination = CardBookingPending(order: order);
        } else if (status == 'confirmed' ||
            status == 'ongoing' ||
            status == 'paid') {
          destination = CardBookingOnGoing(order: order);
        } else {
          destination = CardBookingHistory(order: order);
        }

        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => destination),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: CachedNetworkImage(
                imageUrl: '${ApiSettings.imageUrl}${_getItemImage(order)}',
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Container(
                  height: 160,
                  color: theme.dividerColor.withValues(alpha: 0.1),
                  child: const Icon(
                    Icons.broken_image,
                    size: 40,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _getItemName(order, context),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _buildStatusBadge(order, context),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_month,
                        size: 16,
                        color: theme.primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "${_formatDate(order.startDate)} - ${_formatDate(order.endDate)}",
                        style: TextStyle(color: theme.hintColor, fontSize: 13),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${order.price} ₪",
                        style: TextStyle(
                          color: theme.primaryColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        order.id == 0
                            ? (isArabic(context)
                                  ? "قيد المزامنة..."
                                  : "Syncing...")
                            : "#${order.id}",
                        style: TextStyle(color: theme.hintColor, fontSize: 12),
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

  // --- دوال مساعدة مُعدلة لدعم بيانات سترايب المحلية ---

  bool isArabic(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar';

  String _getItemName(Order order, BuildContext context) {
    // 1. إذا كان حجز محلي (من سترايب)
    if (order.id == 0) {
      final rawData = order.toJson();
      if (rawData['item_name'] != null) {
        return rawData['item_name'];
      }
    }

    // 2. إذا كان حجز من السيرفر
    final dynamic item = order.item;
    if (item == null) return context.tr('workspace');
    if (item is Room || item is Desk || item is MeetingRoom) return item.name;
    if (item is Map) {
      return item['name'] ?? item['room_name'] ?? context.tr('workspace');
    }
    return context.tr('workspace');
  }

  String _getItemImage(Order order) {
    // 1. إذا كان حجز محلي (من سترايب)
    if (order.id == 0) {
      final rawData = order.toJson();
      if (rawData['item_image'] != null) {
        String path = rawData['item_image'];
        if (path.startsWith('/')) path = path.substring(1);
        return path;
      }
    }

    // 2. إذا كان حجز من السيرفر
    final dynamic item = order.item;
    String path = '';
    if (item is Room || item is Desk || item is MeetingRoom) {
      path = item.image;
    } else if (item is Map) {
      path = item['image'] ?? '';
    }
    if (path.startsWith('/')) path = path.substring(1);
    return path;
  }

  String _formatDate(dynamic date) {
    if (date == null) return "";
    String d = date.toString();
    return d.contains(' ') ? d.split(' ')[0] : d;
  }

  Widget _buildStatusBadge(Order order, BuildContext context) {
    String status = (order.status ?? 'pending').toLowerCase();
    bool isDone =
        status == 'confirmed' || status == 'ongoing' || status == 'paid';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDone
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        context.tr(isDone ? 'status_confirmed' : 'status_pending'),
        style: TextStyle(
          color: isDone ? Colors.green : Colors.orange[800],
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 40),
          const SizedBox(height: 10),
          Text(context.tr('error_occured')),
          TextButton(onPressed: _fetchData, child: Text(context.tr('retry'))),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.2),
        const Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey),
        const SizedBox(height: 20),
        Center(
          child: Text(
            context.tr('no_bookings_msg'),
            style: const TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      ],
    );
  }
}
