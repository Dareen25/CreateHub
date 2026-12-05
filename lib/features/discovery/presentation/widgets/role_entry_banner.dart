import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../seller/data/seller_config.dart';
import '../discovery_style.dart';

/// Home shows this only for signed-in sellers (open the seller panel) and admins (review products).
/// Customers and guests see nothing here: they just browse every published product.
class RoleEntryBanner extends StatefulWidget {
  const RoleEntryBanner({super.key});
  @override
  State<RoleEntryBanner> createState() => _RoleEntryBannerState();
}

class _RoleEntryBannerState extends State<RoleEntryBanner> {
  Stream<User?>? _auth;

  @override
  void initState() {
    super.initState();
    try {
      _auth = FirebaseAuth.instance.authStateChanges();
    } catch (_) {
      _auth = null; // Firebase not started: show nothing
    }
  }

  @override
  Widget build(BuildContext context) {
    final stream = _auth;
    if (stream == null) return const SizedBox.shrink();
    return StreamBuilder<User?>(
      stream: stream,
      builder: (context, snap) {
        final u = snap.data;
        return u == null ? const SizedBox.shrink() : _RoleView(key: ValueKey(u.uid), uid: u.uid);
      },
    );
  }
}

class _RoleView extends StatefulWidget {
  const _RoleView({super.key, required this.uid});
  final String uid;
  @override
  State<_RoleView> createState() => _RoleViewState();
}

class _RoleViewState extends State<_RoleView> {
  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _doc =
      FirebaseFirestore.instance.collection(SellerConfig.usersCollection).doc(widget.uid).snapshots();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _doc,
      builder: (context, snap) {
        final role = (snap.data?.data()?[SellerConfig.roleField] ?? '').toString().toLowerCase().trim();
        if (role == SellerConfig.sellerValue) {
          return _card(context, Icons.storefront_outlined, tr(context, 'Seller panel', 'لوحة البائع'),
              tr(context, 'Add and manage your products and artworks', 'أضف وأدر منتجاتك وأعمالك الفنية'), '/seller');
        }
        if (role == SellerConfig.adminValue) {
          return _card(context, Icons.fact_check_outlined, tr(context, 'Review products', 'مراجعة المنتجات'),
              tr(context, 'Approve or reject submitted products', 'قبول أو رفض المنتجات المرسلة'), '/admin/products');
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _card(BuildContext context, IconData icon, String title, String sub, String path) {
    final dark = isDark(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: () => context.push(path),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: dark ? DC.darkCard : DC.mint, borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            CircleAvatar(backgroundColor: dark ? DC.mint : DC.ink, child: Icon(icon, size: 20, color: dark ? DC.ink : Colors.white)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                Text(sub, style: const TextStyle(fontSize: 11.5)),
              ]),
            ),
            const Icon(Icons.chevron_right),
          ]),
        ),
      ),
    );
  }
}
