# Portfolio App — Blanco

Aplicación Flutter de portafolio que demuestra diversas habilidades de desarrollo móvil. Utiliza **Clean Architecture** con separación por features, inyección de dependencias con `get_it`, y soporte para Android e iOS.

---

## Pantallas

## Menús principales

### 1. 📷 Escáner de Documentos

**Ruta:** `CameraPage`

Abre la cámara del dispositivo en modo **horizontal** y analiza el encuadre en tiempo real para detectar cédulas/documentos de identidad. El borde del visor cambia de color según la calidad de detección:

- **Verde** — documento detectado correctamente.
- **Naranja** — posible documento, ajustar encuadre.
- **Blanco** — sin documento detectado.

Permite cambiar entre cámara frontal y trasera. Requiere permiso de cámara.

---

### 2. 🔑 Gestión de Huellas

**Ruta:** `FingerprintManagementPage`

Administra huellas digitales almacenadas localmente con persistencia. Permite:

- **Registrar** una nueva huella tocando el sensor biométrico del dispositivo.
- **Verificar** una huella guardada contra el sensor en cualquier momento.
- **Editar** el título/nombre de cada huella registrada.
- **Eliminar** huellas con confirmación previa.

Cada huella muestra su fecha de creación y de última actualización. Requiere sensor biométrico en el dispositivo.

---

### 3. 🐾 Reconocimiento de Animales

**Ruta:** `AnimalRecognitionPage`

Clasifica animales usando un modelo de ML on-device. Ofrece dos modos:

- **Cámara en tiempo real** — apunta la cámara hacia un animal y la clasificación se actualiza automáticamente.
- **Galería** — selecciona una imagen guardada para analizarla.

Detecta **perros**, **gatos** y otros animales. Permite cambiar entre cámara frontal y trasera.

---

### 4. ⏱ Temporizador en Segundo Plano

**Ruta:** `BackgroundTimerPage`

Configura un temporizador por minutos que se ejecuta en segundo plano mediante `flutter_local_notifications`. Al finalizar el tiempo, se dispara una notificación local aunque la app esté cerrada o minimizada.

- Ingresa la cantidad de minutos y presiona **Iniciar**.
- Muestra el estado del temporizador (en curso / completado).
- Puede cancelarse mientras está activo.

---

### 5. 😊 Reconocimiento Emocional

**Ruta:** `EmotionRecognitionPage`

Detecta emociones faciales en tiempo real usando la cámara frontal y ML Kit Face Detection. Identifica tres estados emocionales:

- **Feliz** 😄 — borde dorado.
- **Enojado** 😠 — borde rojo.
- **Normal** 😐 — borde teal.

El borde del visor cambia de color con una animación fluida según la emoción detectada. Permite cambiar entre cámara frontal y trasera.

---

### 6. 🛒 Tienda Online

**Ruta:** `EcommercePage`

Simula una tienda de productos con:

- Listado de productos organizados por categorías.
- Filtrado/búsqueda de productos.
- **Carrito de compras** — agrega, elimina productos y visualiza el total.
- Navegación al resumen del carrito para completar la compra.

Los datos se almacenan localmente con persistencia entre sesiones.

---

### 7. 🛠 Admin de Tienda

**Ruta:** `AdminProductsPage`

Panel de administración de la tienda con dos pestañas:

| Pestaña        | Funcionalidad                                                        |
| -------------- | -------------------------------------------------------------------- |
| **Productos**  | Listar, agregar y eliminar productos con nombre, precio y categoría. |
| **Categorías** | Listar, agregar y eliminar categorías disponibles en la tienda.      |

Comparte el estado con la Tienda Online a través del `EcommerceController` singleton.

---

## Arquitectura

```
lib/
├── core/
│   ├── constants/     # Colores, strings y temas
│   └── di/            # Inyección de dependencias (get_it)
└── features/
    ├── splash/
    ├── home/
    ├── camera/
    ├── fingerprint/
    ├── animal_recognition/
    ├── emotion_recognition/
    ├── timer/
    └── ecommerce/
```

Cada feature sigue la estructura de **Clean Architecture**:

- `data/` — datasources y repositorios concretos.
- `domain/` — entidades, repositorios abstractos y casos de uso.
- `presentation/` — controladores (`ChangeNotifier`) y páginas.

## Dependencias principales

| Paquete                         | Uso                              |
| ------------------------------- | -------------------------------- |
| `camera`                        | Vista previa y captura de cámara |
| `google_mlkit_face_detection`   | Detección facial para emociones  |
| `google_mlkit_image_labeling`   | Clasificación de animales        |
| `google_mlkit_text_recognition` | Soporte OCR                      |
| `local_auth`                    | Autenticación biométrica         |
| `flutter_local_notifications`   | Notificaciones en segundo plano  |
| `image_picker`                  | Selección de imágenes de galería |
| `get_it`                        | Inyección de dependencias        |
| `shared_preferences`            | Persistencia local               |
