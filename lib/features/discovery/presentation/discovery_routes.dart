import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'cubit/discovery_cubit.dart';
import '../discovery_di.dart';
import '../data/discovery_models.dart';
import 'view/search_screen.dart';
import 'view/section_screen.dart';

class DiscoveryRoutes {
  static String section(Section s) => '/discovery/section/${s.name}';
  static String search([Section? s]) => s == null ? '/discovery/search' : '/discovery/search?section=${s.name}';
}

/// Gives its child the shared DiscoveryCubit (one cubit for Home, sections and search).
class DiscoveryScope extends StatelessWidget {
  const DiscoveryScope({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    registerDiscoveryDependencies(GetIt.I);
    return BlocProvider.value(value: GetIt.I<DiscoveryCubit>(), child: child);
  }
}

/// Full-screen routes. Add to AppRouter: routes: [ ..., ...discoveryRoutes ]
/// (Home itself lives in the team's shell: HomeScreen shows DiscoveryHomeView.)
final List<RouteBase> discoveryRoutes = [
  GoRoute(
    path: '/discovery/section/:section',
    builder: (_, s) => DiscoveryScope(child: SectionScreen(section: Section.values.byName(s.pathParameters['section']!))),
  ),
  GoRoute(
    path: '/discovery/search',
    builder: (_, s) {
      final q = s.uri.queryParameters['section'];
      return DiscoveryScope(child: SearchScreen(section: q == null ? null : Section.values.byName(q)));
    },
  ),
];
