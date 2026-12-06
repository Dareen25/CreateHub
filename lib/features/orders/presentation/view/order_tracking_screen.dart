import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/color_manager.dart';
import '../../data/models/order_model.dart';
import '../../data/repos/order_repo.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, this.orderId = ''});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final OrderRepo _orderRepo = OrderRepo();

  static const List<String> _statusFlow = [
    'placed',
    'confirmed',
    'crafting',
    'out_for_delivery',
    'delivered',
  ];

  StepStateType _getStepState(String stepKey, String currentStatus) {
    final currentIndex = _statusFlow.indexOf(currentStatus);
    final stepIndex = _statusFlow.indexOf(stepKey);
    if (currentIndex == -1) return StepStateType.upcoming;
    if (stepIndex < currentIndex) return StepStateType.completed;
    if (stepIndex == currentIndex) return StepStateType.active;
    return StepStateType.upcoming;
  }

  String _getStatusBadgeText(String status) {
    switch (status) {
      case 'placed':
        return 'Placed';
      case 'confirmed':
        return 'Confirmed';
      case 'crafting':
        return 'Crafting';
      case 'out_for_delivery':
        return 'On the Way';
      case 'delivered':
        return 'Delivered';
      default:
        return 'Processing';
    }
  }

  String _formatStepTime(DateTime? dt, String fallback) {
    if (dt == null) return fallback;
    return DateFormat('MMM d, h:mm a').format(dt);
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
        child: StreamBuilder<OrderModel?>(
          stream: _orderRepo.watchOrderById(widget.orderId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                widget.orderId.isNotEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            final order = snapshot.data;
            final orderNumber = order?.orderNumber ?? '#CH-2026-8419';
            final currentStatus = order?.status ?? 'crafting';
            final arrivalText = order != null
                ? DateFormat('EEE, MMM d').format(order.estimatedDeliveryStart)
                : 'Tue, Nov 25';
            final destination = order?.destination ?? 'Maadi, Cairo';
            final studiosText = order?.studiosSummary ?? 'Sara Ahmed';
            final paymentMethod = order?.paymentMethod ?? 'Cash on Delivery';
            final totalAmount = order?.totalAmount ?? 2034.0;
            final items =
                order?.items ??
                const [
                  OrderItemModel(
                    itemId: 'sample_1',
                    itemType: 'artwork',
                    name: 'Felucca Sunset Canvas',
                    imageUrl: '',
                    price: 1450,
                    quantity: 1,
                    variant: 'Peach Frame',
                  ),
                ];

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 16.0,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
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
                            Icons.arrow_back,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            }
                          },
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Order $orderNumber',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.mint.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Estimated Arrival',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              arrivalText,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _getStatusBadgeText(currentStatus),
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cardBorder, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Order Status',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildStatusStep(
                          icon: Icons.check,
                          title: 'Order Placed',
                          subtitle: _formatStepTime(
                            order?.statusTimestamps['placed'] ??
                                order?.createdAt,
                            'Nov 22, 11:52 AM',
                          ),
                          state: _getStepState('placed', currentStatus),
                        ),
                        const SizedBox(height: 18),
                        _buildStatusStep(
                          icon: Icons.check,
                          title: 'Confirmed by Studio',
                          subtitle: _formatStepTime(
                            order?.statusTimestamps['confirmed'],
                            'Nov 22, 12:15 PM',
                          ),
                          state: _getStepState('confirmed', currentStatus),
                        ),
                        const SizedBox(height: 18),
                        _buildStatusStep(
                          icon: Icons.brush_outlined,
                          title: 'Preparing & Crafting',
                          subtitle: '$studiosText is crafting your order',
                          state: _getStepState('crafting', currentStatus),
                        ),
                        const SizedBox(height: 18),
                        _buildStatusStep(
                          icon: Icons.local_shipping_outlined,
                          title: 'Out for Delivery',
                          subtitle: '$destination courier',
                          state: _getStepState(
                            'out_for_delivery',
                            currentStatus,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _buildStatusStep(
                          icon: Icons.home_outlined,
                          title: 'Delivered',
                          subtitle: paymentMethod,
                          state: _getStepState('delivered', currentStatus),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cardBorder, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Items (${items.fold<int>(0, (sum, item) => sum + item.quantity)})',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ...List.generate(items.length, (index) {
                          final item = items[index];
                          final subtitleParts = <String>[
                            'Qty ${item.quantity}',
                            if (item.variant != null &&
                                item.variant!.isNotEmpty)
                              item.variant!,
                          ];

                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index == items.length - 1 ? 0 : 14.0,
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    color: AppColors.background,
                                    child: item.imageUrl.isNotEmpty
                                        ? Image.network(
                                            item.imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                const Icon(
                                                  Icons.image_outlined,
                                                  color: AppColors.grey,
                                                  size: 20,
                                                ),
                                          )
                                        : const Icon(
                                            Icons.palette_outlined,
                                            color: AppColors.grey,
                                            size: 20,
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        subtitleParts.join(' · '),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  _formatCurrency(item.price * item.quantity),
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.0),
                          child: Divider(
                            color: AppColors.cardBorder,
                            thickness: 1,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Paid (${paymentMethod == 'Cash on Delivery' ? 'COD' : paymentMethod})',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              _formatCurrency(totalAmount),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatusStep({
    required IconData icon,
    required String title,
    required String subtitle,
    required StepStateType state,
  }) {
    Color circleBg;
    Color iconColor;
    Color titleColor;
    Border? border;

    switch (state) {
      case StepStateType.completed:
        circleBg = AppColors.primary;
        iconColor = AppColors.white;
        titleColor = AppColors.primary;
        break;
      case StepStateType.active:
        circleBg = AppColors.mint;
        iconColor = AppColors.primary;
        titleColor = AppColors.primary;
        border = Border.all(color: AppColors.primary, width: 1.2);
        break;
      case StepStateType.upcoming:
        circleBg = AppColors.cream;
        iconColor = AppColors.grey;
        titleColor = AppColors.grey;
        break;
    }

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: circleBg,
            shape: BoxShape.circle,
            border: border,
          ),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11.5, color: AppColors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

enum StepStateType { completed, active, upcoming }
