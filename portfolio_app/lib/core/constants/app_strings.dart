abstract final class AppStrings {
  // App
  static const String appTitle = 'Portfolio App';
  static const String brandName = 'Blanco';

  // Home
  static const String homeTitle = 'Habilidades';
  static const String cameraTitle = 'Escáner de Documentos';
  static const String cameraSubtitle = 'Detección automática de documentos';
  static const String fingerprintTitle = 'Gestión de Huellas';
  static const String fingerprintSubtitle =
      'Escanear y verificar huellas digitales';
  static const String animalTitle = 'Reconocimiento de Animales';
  static const String animalSubtitle =
      'Detecta perros y gatos con cámara o galería';
  static const String timerTitle = 'Temporizador en Segundo Plano';
  static const String timerSubtitle =
      'Notificación al completarse, incluso con la app cerrada';

  // Camera
  static const String cameraPermissionDenied = 'Permiso de cámara denegado';
  static const String cameraSearching = 'Buscando documento...';
  static const String cameraDetected = 'Cédula Detectada';
  static const String cameraPossible = 'Posible documento detectado';
  static const String cameraAlign = 'Alinee mejor el documento';
  static const String cameraPutId = 'Coloque una cédula';
  static const String cameraTooFar = 'Acerque más el documento';
  static const String cameraIncomplete = 'Documento incompleto';

  // Fingerprint
  static const String fingerprintManagement = 'Gestión de Huellas';
  static const String fingerprintScan = 'Escanear Huella';
  static const String fingerprintScanSensor =
      'Toca el sensor para escanear tu huella';
  static const String fingerprintVerifySensor =
      'Toca el sensor para verificar tu huella';
  static const String fingerprintNoSupport =
      'Este dispositivo no soporta autenticación biométrica';
  static const String fingerprintNoSensor =
      'No se detectó sensor de huellas dactilares';
  static const String fingerprintScanSuccess = 'Escaneo exitoso';
  static const String fingerprintAuthFailed =
      'Autenticación fallida. Intenta nuevamente.';
  static const String fingerprintSaveTitle = 'Guardar Huella';
  static const String fingerprintEmpty = 'No hay huellas registradas';
  static const String fingerprintAdd =
      'Presiona + para escanear una nueva huella';

  // Animal Recognition
  static const String animalNotDetected = 'No detectado';
  static const String animalDog = 'Perro';
  static const String animalCat = 'Gato';

  // Emotion Recognition
  static const String emotionTitle = 'Reconocimiento Emocional';
  static const String emotionSubtitle =
      'Detecta emociones: feliz, triste, enojado y aburrido';

  // Timer
  static const String timerBackground = 'Tareas en Segundo Plano';
  static const String timerConfigure = 'Configura el temporizador';
  static const String timerNotification = '¡Tiempo completado!';
  static const String timerCompleted = '¡Completado!';
  static const String timerRunning = 'Temporizador en curso';

  // Ecommerce
  static const String ecommerceTitle = 'Tienda Online';
  static const String ecommerceSubtitle =
      'Busca productos, agrega al carrito y compra';
  static const String adminTitle = 'Admin de Tienda';
  static const String adminSubtitle = 'Gestiona productos y categorías';

  // Common
  static const String cancel = 'Cancelar';
  static const String save = 'Guardar';
  static const String delete = 'Eliminar';
  static const String close = 'Cerrar';
  static const String edit = 'Editar título';
  static const String verify = 'Verificar huella';
  static const String confirmDelete = '¿Estás seguro de eliminar esta huella?';
  static const String deleted = 'Huella eliminada exitosamente';
  static const String titleUpdated = 'Título actualizado';
}
