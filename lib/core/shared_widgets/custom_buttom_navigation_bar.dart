// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';

// import '../../features/cart/presentation/cubit/cart_cubit.dart';
// import '../../features/cart/presentation/cubit/cart_state.dart';
// import '../../l10n/generated/app_localizations.dart';
// import '../constants/color_manager.dart';
// import '../router/nav_helper.dart';

// class CustomBottomNavigationBar extends StatelessWidget {
//   const CustomBottomNavigationBar({
//     this.currentIndex,
//     this.onTap,
//     super.key,
//   });

//   final int? currentIndex;
//   final ValueChanged<int>? onTap;

//   @override
//   Widget build(BuildContext context) {
//     final l10n = AppLocalizations.of(context)!;
//     final activeIndex =
//         currentIndex ??
//         NavHelper.getCurrentIndex(GoRouterState.of(context).uri.path);

//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final barBg = isDark ? AppColors.neutral900 : AppColors.white;
//     final borderColor = isDark ? AppColors.neutral800 : AppColors.cardBorder;
//     final selectedColor = isDark ? AppColors.neutral50 : AppColors.primary;

//     return SafeArea(
//       top: false,
//       child: Padding(
//         padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
//         child: Container(
//           decoration: BoxDecoration(
//             color: barBg,
//             borderRadius: BorderRadius.circular(24),
//             border: Border.all(color: borderColor),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.primary.withValues(
//                   alpha: isDark ? 0.25 : 0.05,
//                 ),
//                 blurRadius: 14,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(24),
//             child: BlocBuilder<CartCubit, CartState>(
//               builder: (context, cartState) {
//                 final itemCount = cartState.totalItemsCount;
//                 return NavigationBarTheme(
//                   data: NavigationBarThemeData(
//                     height: 60,
//                     backgroundColor: barBg,
//                     indicatorColor: Colors.transparent,
//                     overlayColor: WidgetStateProperty.all(Colors.transparent),
//                     iconTheme: WidgetStateProperty.resolveWith((states) {
//                       final isSelected = states.contains(WidgetState.selected);
//                       return IconThemeData(
//                         size: 22,
//                         color: isSelected ? selectedColor : AppColors.grey,
//                       );
//                     }),
//                     labelTextStyle: WidgetStateProperty.resolveWith((states) {
//                       final isSelected = states.contains(WidgetState.selected);
//                       return TextStyle(
//                         fontSize: 11,
//                         fontWeight: isSelected
//                             ? FontWeight.w600
//                             : FontWeight.w500,
//                         color: isSelected ? selectedColor : AppColors.grey,
//                       );
//                     }),
//                   ),
//                   child: NavigationBar(
//                     selectedIndex: activeIndex,
//                     onDestinationSelected:
//                         onTap ??
//                         (index) => NavHelper.onItemTapped(context, index),
//                     destinations: [
//                       NavigationDestination(
//                         icon: const Icon(Icons.home_outlined),
//                         selectedIcon: const Icon(Icons.home_rounded),
//                         label: l10n.home,
//                       ),
//                       NavigationDestination(
//                         icon: Badge(
//                           isLabelVisible: itemCount > 0,
//                           label: Text('$itemCount'),
//                           child: const Icon(Icons.shopping_cart_outlined),
//                         ),
//                         selectedIcon: Badge(
//                           isLabelVisible: itemCount > 0,
//                           label: Text('$itemCount'),
//                           child: const Icon(Icons.shopping_cart_rounded),
//                         ),
//                         label: l10n.cart,
//                       ),
//                       NavigationDestination(
//                         icon: const Icon(Icons.person_outline_rounded),
//                         selectedIcon: const Icon(Icons.person_rounded),
//                         label: l10n.profile,
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
