import 'package:get_it/get_it.dart';
import 'data/product_review_repository.dart';
import 'presentation/cubit/product_review_cubit.dart';

/// Safe to call many times (ReviewScope calls it). Needs Firebase.initializeApp() in main.dart.
void registerProductReviewDependencies(GetIt sl) {
  if (sl.isRegistered<ProductReviewCubit>()) return;
  sl.registerLazySingleton<ProductReviewRepository>(() => FirestoreProductReviewRepository());
  sl.registerLazySingleton<ProductReviewCubit>(() => ProductReviewCubit(sl())..load());
}
