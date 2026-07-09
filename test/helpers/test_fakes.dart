import 'package:local_auth/local_auth.dart';
import 'package:portfolio_app/features/ecommerce/domain/entities/category.dart';
import 'package:portfolio_app/features/ecommerce/domain/entities/product.dart';
import 'package:portfolio_app/features/ecommerce/domain/repositories/product_repository.dart';
import 'package:portfolio_app/features/fingerprint/data/datasources/fingerprint_local_datasource.dart';
import 'package:portfolio_app/features/fingerprint/data/models/fingerprint_model.dart';
import 'package:portfolio_app/features/fingerprint/domain/entities/fingerprint.dart';
import 'package:portfolio_app/features/fingerprint/domain/repositories/fingerprint_repository.dart';
import 'package:portfolio_app/features/timer/data/repositories/timer_repository_impl.dart';
import 'package:portfolio_app/features/timer/domain/entities/timer_config.dart';
import 'package:portfolio_app/features/timer/domain/repositories/timer_repository.dart';

/// Datasource de huellas en memoria (reemplaza SharedPreferences).
class InMemoryFingerprintDatasource implements FingerprintLocalDatasource {
  List<FingerprintModel> stored = [];

  @override
  Future<List<FingerprintModel>> getAll() async => List.of(stored);

  @override
  Future<void> saveAll(List<FingerprintModel> fingerprints) async {
    stored = List.of(fingerprints);
  }
}

/// Repositorio de huellas que registra las llamadas recibidas,
/// para verificar que los casos de uso delegan correctamente.
class RecordingFingerprintRepository implements FingerprintRepository {
  final List<String> calls = [];
  List<Fingerprint> fingerprints = [];

  @override
  Future<List<Fingerprint>> getAll() async {
    calls.add('getAll');
    return List.of(fingerprints);
  }

  @override
  Future<Fingerprint?> getById(String id) async {
    calls.add('getById:$id');
    for (final f in fingerprints) {
      if (f.id == id) return f;
    }
    return null;
  }

  @override
  Future<void> add(Fingerprint fingerprint) async {
    calls.add('add:${fingerprint.id}');
    fingerprints.add(fingerprint);
  }

  @override
  Future<void> update(Fingerprint fingerprint) async {
    calls.add('update:${fingerprint.id}');
    final index = fingerprints.indexWhere((f) => f.id == fingerprint.id);
    if (index != -1) fingerprints[index] = fingerprint;
  }

  @override
  Future<void> delete(String id) async {
    calls.add('delete:$id');
    fingerprints.removeWhere((f) => f.id == id);
  }

  @override
  Future<void> clear() async {
    calls.add('clear');
    fingerprints.clear();
  }
}

/// Autenticación biométrica falsa y configurable.
/// Extiende [LocalAuthentication] sobrescribiendo solo lo que usa la app.
class FakeLocalAuthentication extends LocalAuthentication {
  bool canCheck;
  bool deviceSupported;
  bool authResult;
  bool throwOnAuthenticate;
  int authenticateCalls = 0;
  String? lastLocalizedReason;

  FakeLocalAuthentication({
    this.canCheck = true,
    this.deviceSupported = true,
    this.authResult = true,
    this.throwOnAuthenticate = false,
  });

  @override
  Future<bool> get canCheckBiometrics async => canCheck;

  @override
  Future<bool> isDeviceSupported() async => deviceSupported;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<Object?> authMessages = const [],
    Object? options,
  }) async {
    authenticateCalls++;
    lastLocalizedReason = localizedReason;
    if (throwOnAuthenticate) {
      throw Exception('Fallo simulado del sensor');
    }
    return authResult;
  }
}

/// Repositorio de productos/categorías en memoria.
class FakeProductRepository implements ProductRepository {
  FakeProductRepository({
    List<Product>? products,
    List<Category>? categories,
  })  : products = List.of(products ?? const []),
        categories = List.of(categories ?? const []);

  final List<Product> products;
  final List<Category> categories;

  @override
  Future<List<Product>> getProducts() async => List.of(products);

  @override
  Future<void> addProduct(Product product) async => products.add(product);

  @override
  Future<void> deleteProduct(String id) async =>
      products.removeWhere((p) => p.id == id);

  @override
  Future<List<Category>> getCategories() async => List.of(categories);

  @override
  Future<void> addCategory(Category category) async => categories.add(category);

  @override
  Future<void> deleteCategory(String id) async =>
      categories.removeWhere((c) => c.id == id);
}

/// Repositorio de timer que registra el orden de las llamadas.
class FakeTimerRepository implements TimerRepository {
  final List<String> callOrder = [];
  final List<TimerConfig> scheduledConfigs = [];
  int cancelCount = 0;

  @override
  Future<void> requestPermissions() async => callOrder.add('requestPermissions');

  @override
  Future<void> scheduleNotification(TimerConfig config) async {
    callOrder.add('scheduleNotification');
    scheduledConfigs.add(config);
  }

  @override
  Future<void> cancelNotification() async {
    callOrder.add('cancelNotification');
    cancelCount++;
  }
}

/// Llamada registrada por [FakeNotificationDatasource.schedule].
class ScheduledNotification {
  final int id;
  final String title;
  final String body;
  final DateTime scheduledTime;

  const ScheduledNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledTime,
  });
}

/// Datasource de notificaciones falso (reemplaza flutter_local_notifications).
class FakeNotificationDatasource implements NotificationDatasource {
  final List<ScheduledNotification> scheduled = [];
  final List<int> cancelled = [];
  int initializeCount = 0;
  int permissionRequests = 0;

  @override
  Future<void> initialize() async => initializeCount++;

  @override
  Future<void> requestPermissions() async => permissionRequests++;

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    scheduled.add(ScheduledNotification(
      id: id,
      title: title,
      body: body,
      scheduledTime: scheduledTime,
    ));
  }

  @override
  Future<void> cancel(int id) async => cancelled.add(id);
}
