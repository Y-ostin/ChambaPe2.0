# 🚀 ChambaPE - Demo Flutter

## 📱 Descripción

ChambaPE es una aplicación Flutter monolítica que conecta usuarios que necesitan trabajadores especializados con trabajadores disponibles en su área. 

### Características:
- ✅ Registro y login para Usuarios y Trabajadores
- ✅ Flujo completo de solicitud de trabajo
- ✅ Matching inteligente basado en habilidades y proximidad
- ✅ Almacenamiento local con SharedPreferences
- ✅ Interfaz intuitiva y responsiva

---

## 🎯 Flujos Principales

### **Flujo 1: Usuario**
```
1. Usuario se registra
   ↓
2. Usuario inicia sesión
   ↓
3. Usuario crea solicitud de trabajo
   - Especifica título, descripción
   - Selecciona profesión y habilidades requeridas
   - Define radio de búsqueda
   ↓
4. Espera trabajadores disponibles
   ↓
5. Ve solicitudes de trabajadores cercanos
   ↓
6. Acepta o rechaza trabajador
```

### **Flujo 2: Trabajador**
```
1. Trabajador se registra
   - Proporciona profesión y experiencia
   - Lista habilidades
   ↓
2. Trabajador inicia sesión
   ↓
3. Marca su disponibilidad para hoy
   ↓
4. Ve solicitudes disponibles cercanas
   - Que coincidan con su perfil profesional
   - Que estén dentro del radio de búsqueda
   ↓
5. Aplica a solicitudes de interés
   ↓
6. Espera respuesta del usuario
```

---

## 📋 Requisitos Previos

- Flutter SDK (v3.0.0 o superior)
- Dart SDK (incluido con Flutter)
- Android Studio / Xcode (según tu plataforma)
- Un dispositivo físico o emulador

### Verificar instalación:
```bash
flutter doctor
```

---

## 🛠️ Instalación

### 1. Clonar el proyecto
```bash
cd c:\Users\ASUS\Desktop\ChambaPE\chambape_flutter
```

### 2. Instalar dependencias
```bash
flutter pub get
```

### 3. Limpiar build previos
```bash
flutter clean
```

### 4. Ejecutar la aplicación
```bash
# En emulador
flutter run

# En dispositivo específico
flutter run -d <device-id>

# Con logs
flutter run -v
```

---

## 📁 Estructura del Proyecto

```
lib/
├── main.dart                    # Punto de entrada
├── models/
│   └── models.dart             # Modelos de datos (User, Worker, Job, etc.)
├── services/
│   ├── auth_service.dart       # Autenticación y almacenamiento
│   └── matching_service.dart   # Lógica de matching
├── screens/
│   ├── auth/
│   │   ├── auth_screens.dart   # Splash, Usuario login/registro
│   │   └── worker_auth_screens.dart # Trabajador login/registro
│   ├── user/
│   │   └── user_home_screen.dart # Home usuario, crear solicitudes
│   └── worker/
│       └── worker_home_screen.dart # Home trabajador, disponibilidad
└── widgets/
    └── common_widgets.dart      # Componentes reutilizables
```

---

## 🎮 Cómo Usar la Aplicación

### Demo: Usuario

1. **Pantalla Inicial**
   - Toca "Soy Usuario"

2. **Selección**
   - Toca "Registrarse"

3. **Registro de Usuario**
   - Nombre: "Juan Pérez"
   - Email: "juan@email.com"
   - Teléfono: "+51987654321"
   - Contraseña: "123456"
   - Toca "Registrarse"

4. **Login**
   - Vuelve a la pantalla anterior
   - Toca "Iniciar Sesión"
   - Email: "juan@email.com"
   - Contraseña: "123456"
   - Toca "Iniciar Sesión"

5. **Home Usuario**
   - Toca el botón flotante (+) para crear nueva solicitud

6. **Crear Solicitud**
   - Título: "Reparación de tuberías"
   - Descripción: "Tubería rota en cocina"
   - Profesión: "Plomero"
   - Habilidades: "reparación, instalación"
   - Radio: 5 km
   - Toca "Crear Solicitud"

7. **Esperar Trabajadores**
   - En la pantalla de home aparecerán trabajadores que apliquen
   - Puedes aceptar o rechazar

### Demo: Trabajador

1. **Pantalla Inicial**
   - Toca "Soy Trabajador"

2. **Selección**
   - Toca "Registrarse"

3. **Registro de Trabajador**
   - Nombre: "Carlos López"
   - Email: "carlos@email.com"
   - Teléfono: "+51987654322"
   - Contraseña: "123456"
   - Profesión: "Plomero"
   - Experiencia: "5 años"
   - Habilidades: "reparación, instalación, mantenimiento"
   - Toca "Registrarse"

4. **Login**
   - Email: "carlos@email.com"
   - Contraseña: "123456"

5. **Marcar Disponibilidad**
   - Toca "Disponible"
   - Toca "Guardar Disponibilidad"

6. **Ver Solicitudes**
   - Aparecerán las solicitudes disponibles
   - Toca "Aplicar Ahora"

7. **Esperar Respuesta**
   - El usuario verá tu aplicación
   - Puede aceptarla o rechazarla

---

## 📊 Modelos de Datos

### User (Usuario)
```dart
- id: String
- nombre: String
- email: String
- telefono: String
- contrasena: String
- latitud: double
- longitud: double
- fechaRegistro: DateTime
```

### Worker (Trabajador)
```dart
- id: String
- nombre: String
- email: String
- telefono: String
- contrasena: String
- profesion: String
- experiencia: String
- habilidades: List<String>
- latitud: double
- longitud: double
- disponibilidad: AvailabilityStatus
- fechaRegistro: DateTime
```

### JobRequest (Solicitud de Trabajo)
```dart
- id: String
- usuarioId: String
- titulo: String
- descripcion: String
- profesionRequerida: String
- habilidadesRequeridas: List<String>
- latitud: double
- longitud: double
- radioBusqueda: double (metros)
- fechaCreacion: DateTime
- estado: JobStatus
```

### JobApplication (Aplicación del Trabajador)
```dart
- id: String
- solicitudId: String
- trabajadorId: String
- fechaAplicacion: DateTime
- estado: JobStatus
- distancia: double (metros)
```

---

## 🔍 Lógica de Matching

El sistema de matching funciona así:

1. **Filtrado por Estado**
   - Solo considera solicitudes en estado "pendiente"

2. **Filtrado por Distancia**
   - Calcula la distancia Haversine entre trabajador y usuario
   - Solo incluye si está dentro del radio de búsqueda

3. **Filtrado por Profesión**
   - Verifica que la profesión del trabajador coincida con la requerida

4. **Filtrado por Habilidades**
   - Al menos una habilidad del trabajador debe coincidir con las requeridas

5. **Filtrado por Disponibilidad**
   - El trabajador debe estar marcado como "disponible"

6. **Ordenamiento**
   - Ordena por distancia (más cercano primero)

---

## 🧪 Datos de Prueba

Para hacer pruebas completas, necesitas:

**Usuario 1:**
- Email: `usuario1@test.com`
- Contraseña: `123456`

**Trabajador 1:**
- Email: `trabajador1@test.com`
- Contraseña: `123456`
- Profesión: `Plomero`
- Habilidades: `reparación, instalación`

**Trabajador 2:**
- Email: `trabajador2@test.com`
- Contraseña: `123456`
- Profesión: `Electricista`
- Habilidades: `reparación, instalación eléctrica`

---

## 🐛 Notas Importantes

- **Almacenamiento Local**: Los datos se guardan en SharedPreferences (local del dispositivo)
- **Ubicación Simulada**: Para demo, la ubicación se simula aleatoriamente cerca de Lima (-12.0462, -77.0369)
- **Sin Backend**: Esta es una aplicación completamente offline con almacenamiento local
- **Demo**: Puedes tener múltiples usuarios/trabajadores en el mismo dispositivo

---

## 📱 Pantallas Principales

| Pantalla | Descripción |
|----------|-------------|
| SplashScreen | Pantalla inicial con opciones |
| RegisterUserScreen | Registro de usuario |
| LoginUserScreen | Login de usuario |
| UserHomeScreen | Home del usuario con solicitudes pendientes |
| CreateJobScreen | Crear nueva solicitud de trabajo |
| RegisterWorkerScreen | Registro de trabajador |
| LoginWorkerScreen | Login de trabajador |
| WorkerHomeScreen | Home del trabajador con solicitudes disponibles |
| WorkerAvailabilityScreen | Editar disponibilidad |

---

## 🚀 Build para Producción

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

---

## 📚 Dependencias Principales

- `provider`: State management
- `shared_preferences`: Almacenamiento local
- `intl`: Internacionalización
- `geolocator`: Ubicación (preparado para futuro)

---

## 🎨 Colores de la App

- **Usuario**: Azul (Colors.blue)
- **Trabajador**: Naranja (Colors.orange)
- **Aceptado**: Verde (Colors.green)
- **Rechazado**: Rojo (Colors.red)

---

## 🔄 Próximas Mejoras

- [ ] Integración con backend real
- [ ] Geolocalización en tiempo real
- [ ] Chat en vivo entre usuario y trabajador
- [ ] Sistema de calificaciones y reseñas
- [ ] Historial de trabajos completados
- [ ] Pagos integrados

---

## 📞 Soporte

Para problemas o preguntas:

1. Verifica los logs: `flutter run -v`
2. Limpia el caché: `flutter clean && flutter pub get`
3. Reconstruye: `flutter run`

¡Disfruta usando ChambaPE! 🎉