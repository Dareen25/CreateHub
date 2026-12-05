import 'package:flutter/material.dart';

import '../../../discovery/presentation/view/discovery_home_view.dart';

/// Home tab. The content (categories, featured products, search entry)
/// is built by the Product Discovery feature.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const DiscoveryHomeView();
}
