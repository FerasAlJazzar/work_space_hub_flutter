class BookingModel {
  final String id;
  final String spaceName;
  final String imageUrl;
  final String status;
  final DateTime startDate;
  final DateTime endDate;
  final String paymentMethod;
  final double totalAmount;
  final int capacity;

  BookingModel({
    required this.id,
    required this.spaceName,
    required this.imageUrl,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.paymentMethod,
    required this.totalAmount,
    required this.capacity,
  });
}
