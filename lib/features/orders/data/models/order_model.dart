import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItemModel {
  final String itemId;
  final String itemType;
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;
  final String? variant;
  final String artistName;

  const OrderItemModel({
    required this.itemId,
    required this.itemType,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    this.variant,
    this.artistName = 'Egyptian Maker',
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      itemId: map['itemId']?.toString() ?? '',
      itemType: map['itemType']?.toString() ?? 'artwork',
      name: map['name']?.toString() ?? 'Untitled Piece',
      imageUrl: map['imageUrl']?.toString() ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      variant: map['variant']?.toString(),
      artistName: map['artistName']?.toString() ?? 'Egyptian Maker',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'itemType': itemType,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
      if (variant != null) 'variant': variant,
      'artistName': artistName,
    };
  }
}

class OrderModel {
  final String id;
  final String orderNumber;
  final String userId;
  final String destination;
  final String paymentMethod;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final DateTime estimatedDeliveryStart;
  final DateTime estimatedDeliveryEnd;
  final Map<String, DateTime> statusTimestamps;
  final List<OrderItemModel> items;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.destination,
    required this.paymentMethod,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    required this.estimatedDeliveryStart,
    required this.estimatedDeliveryEnd,
    required this.statusTimestamps,
    required this.items,
  });

  String get studiosSummary {
    final studios = items.map((e) => e.artistName).toSet().toList();
    if (studios.isEmpty) return 'our local artisans';
    if (studios.length == 1) return studios.first;
    if (studios.length == 2) return '${studios[0]} and ${studios[1]}';
    return '${studios[0]}, ${studios[1]} & more';
  }

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final rawData = doc.data();
    final data = rawData is Map<String, dynamic>
        ? rawData
        : <String, dynamic>{};

    DateTime parseDate(dynamic val, DateTime fallback) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? fallback;
      return fallback;
    }

    final now = DateTime.now();
    final rawTimestamps =
        data['statusTimestamps'] as Map<String, dynamic>? ?? {};
    final parsedTimestamps = <String, DateTime>{};
    rawTimestamps.forEach((key, value) {
      if (value is Timestamp) {
        parsedTimestamps[key] = value.toDate();
      } else if (value is String) {
        final dt = DateTime.tryParse(value);
        if (dt != null) parsedTimestamps[key] = dt;
      }
    });

    final rawItems = data['items'] as List<dynamic>? ?? [];
    final parsedItems = rawItems
        .map((e) => OrderItemModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();

    return OrderModel(
      id: doc.id,
      orderNumber:
          data['orderNumber']?.toString() ??
          '#CH-${doc.id.substring(0, 6).toUpperCase()}',
      userId: data['userId']?.toString() ?? '',
      destination: data['destination']?.toString() ?? 'Cairo, Egypt',
      paymentMethod: data['paymentMethod']?.toString() ?? 'Cash on Delivery',
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status: data['status']?.toString() ?? 'placed',
      createdAt: parseDate(data['createdAt'], now),
      estimatedDeliveryStart: parseDate(
        data['estimatedDeliveryStart'],
        now.add(const Duration(days: 3)),
      ),
      estimatedDeliveryEnd: parseDate(
        data['estimatedDeliveryEnd'],
        now.add(const Duration(days: 4)),
      ),
      statusTimestamps: parsedTimestamps,
      items: parsedItems,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderNumber': orderNumber,
      'userId': userId,
      'destination': destination,
      'paymentMethod': paymentMethod,
      'totalAmount': totalAmount,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'estimatedDeliveryStart': Timestamp.fromDate(estimatedDeliveryStart),
      'estimatedDeliveryEnd': Timestamp.fromDate(estimatedDeliveryEnd),
      'statusTimestamps': statusTimestamps.map(
        (key, value) => MapEntry(key, Timestamp.fromDate(value)),
      ),
      'items': items.map((e) => e.toMap()).toList(),
    };
  }
}
