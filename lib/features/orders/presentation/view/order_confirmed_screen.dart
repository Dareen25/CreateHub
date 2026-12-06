import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../core/router/route_path.dart';
import '../../data/models/order_model.dart';
import '../../data/repos/order_repo.dart';

class OrderConfirmedScreen extends StatefulWidget {
  final String orderId;

  const OrderConfirmedScreen({super.key, this.orderId = ''});

  @override
  State<OrderConfirmedScreen> createState() => _OrderConfirmedScreenState();
}

class _OrderConfirmedScreenState extends State<OrderConfirmedScreen> {
  final OrderRepo _orderRepo = OrderRepo();
  late Future<OrderModel?> _orderFuture;

  @override
  void initState() {
    super.initState();
    _orderFuture = _orderRepo.getOrderById(widget.orderId);
  }

  String _formatDeliveryRange(DateTime start, DateTime end) {
    final fmt = DateFormat('EEE, MMM d');
    return '${fmt.format(start)} – ${fmt.format(end)}';
  }

  String _formatCurrency(double amount) {
    final fmt = NumberFormat('#,##0', 'en_US');
    return 'EGP ${fmt.format(amount)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FutureBuilder<OrderModel?>(
          future: _orderFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                widget.orderId.isNotEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            final order = snapshot.data;
            final orderNumber = order?.orderNumber ?? '#CH-2026-8419';
            final studiosText =
                order?.studiosSummary ?? 'Sara Ahmed and Nile Studio';
            final deliveryRange = order != null
                ? _formatDeliveryRange(
                    order.estimatedDeliveryStart,
                    order.estimatedDeliveryEnd,
                  )
                : 'Tue, Nov 25 – Wed, Nov 26';
            final destination = order?.destination ?? 'Maadi, Cairo';
            final paymentText = order != null
                ? '${order.paymentMethod} (${_formatCurrency(order.totalAmount)})'
                : 'Cash on Delivery (EGP 2,034)';

            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.cardBorder,
                          width: 1,
                        ),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.close,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(RoutePath.homeRoute);
                          }
                        },
                      ),
                    ),
                  ),

                  const Spacer(flex: 2),

                  Container(
                    width: 88,
                    height: 88,
                    decoration: const BoxDecoration(
                      color: AppColors.mint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 36,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Order Confirmed!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Text(
                      'Thank you for supporting Egyptian makers. $studiosText are preparing your items now.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: AppColors.grey,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cardBorder, width: 1),
                    ),
                    child: Column(
                      children: [
                        _buildDetailRow('Order ID', orderNumber),
                        const SizedBox(height: 14),
                        _buildDetailRow('Estimated Delivery', deliveryRange),
                        const SizedBox(height: 14),
                        _buildDetailRow('Destination', destination),
                        const SizedBox(height: 14),
                        _buildDetailRow('Payment', paymentText),
                      ],
                    ),
                  ),

                  const Spacer(flex: 3),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push(
                          RoutePath.orderTrackingRoute,
                          extra: order?.id ?? widget.orderId,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      icon: const Icon(Icons.local_shipping_outlined, size: 20),
                      label: const Text(
                        'Track My Order',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () {
                        context.go(RoutePath.homeRoute);
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.white,
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(
                          color: AppColors.cardBorder,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Continue Shopping',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextButton.icon(
                    onPressed: () async {
                      final newOrder = await _orderRepo.createOrder(
                        userId: 'test_user_01',
                        destination: 'Maadi, Cairo',
                        paymentMethod: 'Cash on Delivery',
                        totalAmount: 2034,
                        items: const [
                          OrderItemModel(
                            itemId: 'art_101',
                            itemType: 'artwork',
                            name: 'Felucca Sunset Canvas',
                            imageUrl: '',
                            price: 1450,
                            quantity: 1,
                            variant: 'Peach Frame',
                            artistName: 'Sara Ahmed',
                          ),
                          OrderItemModel(
                            itemId: 'prod_202',
                            itemType: 'product',
                            name: 'Nile Ceramic Vase',
                            imageUrl: '',
                            price: 584,
                            quantity: 1,
                            artistName: 'Nile Studio',
                          ),
                        ],
                      );
                      if (!context.mounted) return;
                      context.push(
                        RoutePath.orderTrackingRoute,
                        extra: newOrder.id,
                      );
                    },
                    icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                    label: const Text(
                      'Test: Create Order in Firestore',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.grey),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
