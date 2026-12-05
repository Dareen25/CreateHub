import 'package:createhub/core/router/route_path.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import '../../discovery/data/discovery_models.dart';
import '../../discovery/presentation/discovery_style.dart';
import 'view/artwork_form_screen.dart';
import 'cubit/seller_cubit.dart';
import 'view/seller_dashboard_screen.dart';
import '../seller_di.dart';
import 'view/product_form_screen.dart';

class SellerRoutes {
  static const home = '/seller';
  static const product = '/seller/product'; // pass the Product as `extra` to edit
  static const artwork = '/seller/artwork'; // pass the Artwork as `extra` to edit
}

/// Shared SellerCubit + "sellers only" gate for every seller screen.
class SellerScope extends StatelessWidget {
  const SellerScope({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    registerSellerDependencies(GetIt.I);
    final dark = isDark(context);
    // Keeps the panel readable on wide web windows.
    return BlocProvider.value(
      value: GetIt.I<SellerCubit>(),
      child: ColoredBox(
        color: dark ? DC.ink : DC.cream,
        child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: _Gate(child: child))),
      ),
    );
  }
}

class _Gate extends StatelessWidget {
  const _Gate({required this.child});
  final Widget child;

  /// Shows which account is signed in and which Firestore doc it needs.
  String _who(BuildContext context) {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return tr(context, 'You are not logged in.', 'لم تقم بتسجيل الدخول.');
    return '${u.email ?? ''}\nUID: ${u.uid}\n${tr(context, 'Needs Firestore users/<UID> with role: seller', 'يلزم مستند users/<UID> فيه role: seller')}';
  }

  @override
  Widget build(BuildContext context) {
    final d = context.watch<SellerCubit>().state.data!;
    if (!d.loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (d.notSeller) {
      return discoveryThemed(
        context,
        Scaffold(
          appBar: AppBar(),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.lock_outline, size: 48, color: Colors.grey),
                const SizedBox(height: 12),
                Text(tr(context, 'The seller panel is only for seller accounts.', 'لوحة البائع لحسابات البائعين فقط.'), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                SelectableText(
                  _who(context),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: () => context.go(RoutePath.homeRoute), child: Text(tr(context, 'Back to home', 'العودة للرئيسية'))),
              ]),
            ),
          ),
        ),
      );
    }
    return child;
  }
}

/// Add to AppRouter:  routes: [ ..., ...sellerRoutes() ]
/// Send sellers to SellerRoutes.home after login (works best on web).
List<RouteBase> sellerRoutes() => [
      GoRoute(path: SellerRoutes.home, builder: (_, _) => SellerScope(child: const SellerDashboardScreen())),
      GoRoute(path: SellerRoutes.product, builder: (_, s) => SellerScope(child: ProductFormScreen(product: s.extra as Product?))),
      GoRoute(path: SellerRoutes.artwork, builder: (_, s) => SellerScope(child: ArtworkFormScreen(artwork: s.extra as Artwork?))),
    ];
