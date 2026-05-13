import 'package:get_it/get_it.dart';
import '../../features/fingerprint/data/datasources/fingerprint_local_datasource.dart';
import '../../features/fingerprint/data/repositories/fingerprint_repository_impl.dart';
import '../../features/fingerprint/domain/repositories/fingerprint_repository.dart';
import '../../features/fingerprint/domain/usecases/get_all_fingerprints_usecase.dart';
import '../../features/fingerprint/domain/usecases/add_fingerprint_usecase.dart';
import '../../features/fingerprint/domain/usecases/update_fingerprint_usecase.dart';
import '../../features/fingerprint/domain/usecases/delete_fingerprint_usecase.dart';
import '../../features/fingerprint/presentation/controllers/fingerprint_controller.dart';
import '../../features/camera/data/repositories/document_scanner_repository_impl.dart';
import '../../features/camera/domain/repositories/document_scanner_repository.dart';
import '../../features/camera/presentation/controllers/camera_controller.dart';
import '../../features/animal_recognition/data/repositories/animal_recognition_repository_impl.dart';
import '../../features/animal_recognition/domain/repositories/animal_recognition_repository.dart';
import '../../features/animal_recognition/presentation/controllers/animal_recognition_controller.dart';
import '../../features/emotion_recognition/data/repositories/emotion_recognition_repository_impl.dart';
import '../../features/emotion_recognition/domain/repositories/emotion_recognition_repository.dart';
import '../../features/emotion_recognition/presentation/controllers/emotion_recognition_controller.dart';
import '../../features/ecommerce/data/datasources/product_local_datasource.dart';
import '../../features/ecommerce/data/repositories/product_repository_impl.dart';
import '../../features/ecommerce/domain/repositories/product_repository.dart';
import '../../features/ecommerce/domain/usecases/get_products_usecase.dart';
import '../../features/ecommerce/domain/usecases/add_product_usecase.dart';
import '../../features/ecommerce/domain/usecases/delete_product_usecase.dart';
import '../../features/ecommerce/domain/usecases/get_categories_usecase.dart';
import '../../features/ecommerce/domain/usecases/add_category_usecase.dart';
import '../../features/ecommerce/domain/usecases/delete_category_usecase.dart';
import '../../features/ecommerce/presentation/controllers/ecommerce_controller.dart';
import '../../features/timer/data/repositories/timer_repository_impl.dart';
import '../../features/timer/domain/repositories/timer_repository.dart';
import '../../features/timer/domain/usecases/start_timer_usecase.dart';
import '../../features/timer/domain/usecases/cancel_timer_usecase.dart';
import '../../features/timer/presentation/controllers/timer_controller.dart';

/// Service Locator (Singleton pattern via get_it).
final GetIt sl = GetIt.instance;

/// Registers all dependencies.
/// Call once at app startup in [main].
Future<void> initDependencies() async {
  // ---- Notification datasource (initialized eagerly) ----
  final notificationDatasource = FlutterLocalNotificationsDatasource();
  await notificationDatasource.initialize();
  sl.registerSingleton<NotificationDatasource>(notificationDatasource);

  // ---- Timer ----
  sl.registerLazySingleton<TimerRepository>(
    () => TimerRepositoryImpl(sl<NotificationDatasource>()),
  );
  sl.registerFactory<StartTimerUseCase>(
    () => StartTimerUseCase(sl<TimerRepository>()),
  );
  sl.registerFactory<CancelTimerUseCase>(
    () => CancelTimerUseCase(sl<TimerRepository>()),
  );
  sl.registerFactory<TimerController>(
    () => TimerController(
      startTimer: sl<StartTimerUseCase>(),
      cancelTimer: sl<CancelTimerUseCase>(),
    ),
  );

  // ---- Fingerprint ----
  sl.registerLazySingleton<FingerprintLocalDatasource>(
    () => FingerprintLocalDatasourceImpl(),
  );
  sl.registerLazySingleton<FingerprintRepository>(
    () => FingerprintRepositoryImpl(sl<FingerprintLocalDatasource>()),
  );
  sl.registerFactory<GetAllFingerprintsUseCase>(
    () => GetAllFingerprintsUseCase(sl<FingerprintRepository>()),
  );
  sl.registerFactory<AddFingerprintUseCase>(
    () => AddFingerprintUseCase(sl<FingerprintRepository>()),
  );
  sl.registerFactory<UpdateFingerprintUseCase>(
    () => UpdateFingerprintUseCase(sl<FingerprintRepository>()),
  );
  sl.registerFactory<DeleteFingerprintUseCase>(
    () => DeleteFingerprintUseCase(sl<FingerprintRepository>()),
  );
  sl.registerFactory<FingerprintController>(
    () => FingerprintController(
      getAll: sl<GetAllFingerprintsUseCase>(),
      add: sl<AddFingerprintUseCase>(),
      update: sl<UpdateFingerprintUseCase>(),
      delete: sl<DeleteFingerprintUseCase>(),
    ),
  );

  // ---- Camera ----
  sl.registerFactory<DocumentScannerRepository>(
    () => DocumentScannerRepositoryImpl(),
  );
  sl.registerFactory<DocumentScannerController>(
    () => DocumentScannerController(sl<DocumentScannerRepository>()),
  );

  // ---- Animal Recognition ----
  sl.registerFactory<AnimalRecognitionRepository>(
    () => AnimalRecognitionRepositoryImpl(),
  );
  sl.registerFactory<AnimalRecognitionController>(
    () => AnimalRecognitionController(sl<AnimalRecognitionRepository>()),
  );

  // ---- Emotion Recognition ----
  sl.registerFactory<EmotionRecognitionRepository>(
    () => EmotionRecognitionRepositoryImpl(),
  );
  sl.registerFactory<EmotionRecognitionController>(
    () => EmotionRecognitionController(sl<EmotionRecognitionRepository>()),
  );
  // ---- Ecommerce ----
  sl.registerLazySingleton<ProductLocalDatasource>(
    () => ProductLocalDatasourceImpl(),
  );
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(sl<ProductLocalDatasource>()),
  );
  sl.registerFactory<GetProductsUseCase>(
    () => GetProductsUseCase(sl<ProductRepository>()),
  );
  sl.registerFactory<AddProductUseCase>(
    () => AddProductUseCase(sl<ProductRepository>()),
  );
  sl.registerFactory<DeleteProductUseCase>(
    () => DeleteProductUseCase(sl<ProductRepository>()),
  );
  sl.registerFactory<GetCategoriesUseCase>(
    () => GetCategoriesUseCase(sl<ProductRepository>()),
  );
  sl.registerFactory<AddCategoryUseCase>(
    () => AddCategoryUseCase(sl<ProductRepository>()),
  );
  sl.registerFactory<DeleteCategoryUseCase>(
    () => DeleteCategoryUseCase(sl<ProductRepository>()),
  );
  sl.registerLazySingleton<EcommerceController>(
    () => EcommerceController(
      getProducts: sl<GetProductsUseCase>(),
      addProduct: sl<AddProductUseCase>(),
      deleteProduct: sl<DeleteProductUseCase>(),
      getCategories: sl<GetCategoriesUseCase>(),
      addCategory: sl<AddCategoryUseCase>(),
      deleteCategory: sl<DeleteCategoryUseCase>(),
    ),
  );
}
