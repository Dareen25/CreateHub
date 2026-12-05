import 'package:get_it/get_it.dart';
import 'data/discovery_firestore_repository.dart';
import 'data/discovery_repository.dart';
import 'presentation/cubit/discovery_cubit.dart';

/// Safe to call many times. DiscoveryScope calls it automatically, so the team's di.dart
/// does not need to change. Needs Firebase.initializeApp() in main.dart.
void registerDiscoveryDependencies(GetIt sl) {
  if (sl.isRegistered<DiscoveryCubit>()) return;
  sl.registerLazySingleton<DiscoveryRepository>(() => FirestoreDiscoveryRepository());
  sl.registerLazySingleton<DiscoveryCubit>(() => DiscoveryCubit(sl())..init());
}
