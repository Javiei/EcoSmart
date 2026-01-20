# EcoSmart 🌱

EcoSmart es una aplicación móvil desarrollada en Flutter diseñada para la gestión inteligente y sostenible de residuos. Conecta a los usuarios con la infraestructura de reciclaje local, permitiéndoles localizar botes de basura, reportar problemas y gestionar su perfil.

## Características ✨

*   **🗺️ Mapa Interactivo**: Visualiza la ubicación de botes de basura en tiempo real utilizando mapas de Mapbox.
    *   Indicadores de estado de los botes (Ok, Advertencia, Lleno).
    *   Geolocalización del usuario para encontrar los puntos más cercanos.
    *   Filtrado y visualización detallada de cada punto de recolección.
*   **🔒 Autenticación Segura**: Sistema de inicio de sesión y registro gestionado a través de Firebase Auth.
*   **📝 Reportes**: Funcionalidad para que los ciudadanos reporten incidencias (botes llenos, dañados, etc.).
*   **👤 Perfil de Usuario**: Gestión de información personal.
*   **🌙 Modo Oscuro**: Interfaz moderna y amigable con diseño en modo oscuro por defecto.

## Tecnologías Utilizadas 🛠️

Este proyecto utiliza las siguientes tecnologías y paquetes de Flutter:

*   **[Flutter](https://flutter.dev/)**: Framework principal de desarrollo.
*   **[Firebase](https://firebase.google.com/)**:
    *   `firebase_auth`: Gestión de autenticación de usuarios.
    *   `cloud_firestore`: Base de datos NoSQL para almacenar información de botes y reportes.
*   **[Mapbox](https://www.mapbox.com/)**:
    *   `mapbox_maps_flutter`: Renderizado de mapas vectoriales y skins personalizados.
*   **Ubicación y Permisos**:
    *   `geolocator`: Obtención de la ubicación actual del dispositivo.
    *   `permission_handler`: Gestión de permisos del sistema (ubicación, cámara, etc.).
*   **Diseño**:
    *   `lucide_icons`: Iconos vectoriales modernos.
    *   `google_fonts`: Tipografías personalizadas.

## Estructura del Proyecto 📂

```
lib/
├── main.dart             # Punto de entrada de la aplicación
├── firebase_options.dart # Configuración autogenerada de Firebase
├── models/               # Modelos de datos
├── screens/              # Pantallas de la aplicación
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── map_screen.dart   # Pantalla principal con mapa
│   ├── report_screen.dart
│   └── profile_screen.dart
├── services/             # Lógica de negocio y conexión a APIs
│   ├── auth_service.dart
│   └── firestore_service.dart
├── theme/                # Configuración de estilos y temas
└── widgets/              # Componentes reutilizables
```

## Configuración y Ejecución 🚀

### Requisitos Previos

*   Flutter SDK instalado (versión recomendada >= 3.10.1).
*   Una cuenta de Mapbox y un Token de Acceso.
*   Proyecto de Firebase configurado.

### Pasos

1.  **Clonar el repositorio**:
    ```bash
    git clone https://github.com/tu-usuario/ecosmart.git
    cd ecosmart
    ```

2.  **Instalar dependencias**:
    ```bash
    flutter pub get
    ```

3.  **Configuración de Mapbox**:
    Asegúrate de tener configurado tu token de Mapbox. Actualmente se inicializa en `main.dart`:
    ```dart
    MapboxOptions.setAccessToken("TU_TOKEN_AQUI");
    ```
    *Nota: Para producción, se recomienda configurar el token de manera segura utilizando variables de entorno o archivos de configuración nativos (AndroidManifest.xml / Info.plist).*

4.  **Configuración de Firebase**:
    Este proyecto utiliza `flutterfire`. Asegúrate de tener el archivo `lib/firebase_options.dart` generado correctamente para tu proyecto:
    ```bash
    flutterfire configure
    ```

5.  **Ejecutar la aplicación**:
    ```bash
    flutter run
    ```

## Contribución 🤝

¡Las contribuciones son bienvenidas! Por favor, abre un issue o envía un pull request para mejoras y correcciones.

## Licencia 📄

Este proyecto está bajo la Licencia MIT.
