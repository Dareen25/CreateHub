import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order_model.dart';

class OrderRepo {
  final FirebaseFirestore _firestore;

  OrderRepo({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _ordersCollection => _firestore.collection('orders');

  Future<OrderModel> createOrder({
    required String userId,
    required String destination,
    required String paymentMethod,
    required double totalAmount,
    required List<OrderItemModel> items,
  }) async {
    final docRef = _ordersCollection.doc();
    final now = DateTime.now();
    final randomCode = 1000 + Random().nextInt(9000);
    final orderNumber = '#CH-${now.year}-$randomCode';

    final order = OrderModel(
      id: docRef.id,
      orderNumber: orderNumber,
      userId: userId,
      destination: destination,
      paymentMethod: paymentMethod,
      totalAmount: totalAmount,
      status: 'crafting',
      createdAt: now,
      estimatedDeliveryStart: now.add(const Duration(days: 3)),
      estimatedDeliveryEnd: now.add(const Duration(days: 4)),
      statusTimestamps: {
        'placed': now,
        'confirmed': now.add(const Duration(minutes: 15)),
      },
      items: items,
    );

    await docRef.set(order.toMap());
    return order;
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    if (orderId.isEmpty) return null;
    final doc = await _ordersCollection.doc(orderId).get();
    if (!doc.exists) return null;
    return OrderModel.fromFirestore(doc);
  }

  Stream<OrderModel?> watchOrderById(String orderId) {
    if (orderId.isEmpty) {
      return Stream.value(null);
    }
    return _ordersCollection.doc(orderId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return OrderModel.fromFirestore(doc);
    });
  }
}
