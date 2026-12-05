import 'package:get_it/get_it.dart';
import 'data/seller_config.dart';
import 'data/seller_repository.dart';
import 'presentation/cubit/seller_cubit.dart';

/// Safe to call many times (SellerScope calls it). Needs Firebase.initializeApp() in main.dart.
void registerSellerDependencies(GetIt sl) {
  if (sl.isRegistered<SellerCubit>()) return;
  sl.registerLazySingleton<SellerSession>(() => FirebaseSellerSession());
  sl.registerLazySingleton<SellerRepository>(() => FirestoreSellerRepository());
  sl.registerLazySingleton<SellerCubit>(() => SellerCubit(sl(), sl())..load());
}
