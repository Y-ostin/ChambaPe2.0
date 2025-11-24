# 🛠️ Guía de Desarrollo - ChambaPE Flutter

## Inicio Rápido

### 1. Clonar el repositorio
```bash
cd c:\Users\ASUS\Desktop\ChambaPE\chambape_flutter
```

### 2. Preparar el entorno
```bash
flutter clean
flutter pub get
```

### 3. Ejecutar en desarrollo
```bash
flutter run -v
```

---

## 📚 Arquitectura

### Estructura de Capas

```
Presentation Layer (UI)
    ↓
Business Logic Layer (Services)
    ↓
Data Layer (Models + Storage)
```

### Flujo de Datos

```
UI (Screens)
    ↓
Provider/Consumer (State Management)
    ↓
AuthService (Business Logic)
    ↓
StorageService (Data Access)
    ↓
SharedPreferences (Local Database)
```

---

## 🔧 Servicios Principales

### AuthService
**Responsabilidades:**
- Registro de usuarios y trabajadores
- Login de usuarios y trabajadores
- Logout
- Gestión de sesiones

**Métodos principales:**
```dart
Future<String?> registerUser({...}) // null si éxito
Future<String?> loginUser({...})
Future<String?> registerWorker({...})
Future<String?> loginWorker({...})
Future<void> logout()
```

### StorageService
**Responsabilidades:**
- Guardar y recuperar usuarios
- Guardar y recuperar trabajadores
- Guardar y recuperar solicitudes de trabajo
- Guardar y recuperar aplicaciones

**Métodos principales:**
```dart
Future<void> saveUser(User user)
Map<String, User> getUsers()
User? getUserById(String id)
User? getUserByEmail(String email)

// Métodos similares para Worker, JobRequest, JobApplication
```

### MatchingService
**Responsabilidades:**
- Calcular distancias entre ubicaciones
- Filtrar solicitudes disponibles para trabajadores
- Verificar coincidencia de habilidades

**Métodos principales:**
```dart
List<Map<String, dynamic>> getAvailableJobsForWorker(Worker worker)
List<Map<String, dynamic>> getPendingJobsForUser(User user)
bool _matchesRequirements(Worker worker, JobRequest request)
double _calculateDistance(double lat1, double lon1, double lat2, double lon2)
```

---

## 📱 Componentes de UI

### Widgets Reutilizables

#### PrimaryButton
```dart
PrimaryButton(
  label: 'Aceptar',
  backgroundColor: Colors.green,
  onPressed: () { /* acción */ },
  isLoading: false,
)
```

#### CustomTextField
```dart
CustomTextField(
  label: 'Email',
  hint: 'tu@email.com',
  controller: _emailController,
  keyboardType: TextInputType.emailAddress,
  obscureText: false,
  validator: (value) { /* validación */ },
)
```

#### InfoCard
```dart
InfoCard(
  title: 'Solicitudes Pendientes',
  subtitle: '3 solicitudes esperan tu respuesta',
  trailing: '3',
  onTap: () { /* acción */ },
  backgroundColor: Colors.blue.shade50,
)
```

---

## 🔐 Gestión de Estado

### Provider Pattern

```dart
// Para acceder al servicio de autenticación
final authService = Provider.of<AuthService>(context, listen: false);

// Para reaccionar a cambios
Consumer<AuthService>(
  builder: (context, authService, child) {
    if (authService.isLoggedIn) {
      return HomeScreen();
    }
    return LoginScreen();
  },
)
```

---

## 📊 Flujo de Datos: Creación de Solicitud

```
1. Usuario en CreateJobScreen
   ↓
2. Completa formulario
   ↓
3. Toca "Crear Solicitud"
   ↓
4. Valida campos
   ↓
5. Crea objeto JobRequest
   ↓
6. Llama authService.storage.saveJobRequest(jobRequest)
   ↓
7. Guarda en SharedPreferences
   ↓
8. Muestra éxito
   ↓
9. Navega a UserHomeScreen
   ↓
10. UserHomeScreen consulta getPendingJobsForUser()
    ↓
11. Muestra trabajadores que aplicaron
```

---

## 🔍 Flujo de Matching: Obtener Solicitudes para Trabajador

```
1. Trabajador en WorkerHomeScreen
   ↓
2. initState() llama getAvailableJobsForWorker(worker)
   ↓
3. Obtiene todas las JobRequest
   ↓
4. Por cada solicitud:
   - Verifica estado == pendiente
   - Calcula distancia (Haversine)
   - Verifica distancia <= radioBusqueda
   - Verifica profesión coincida
   - Verifica al menos una habilidad coincida
   - Verifica disponibilidad == disponible
   ↓
5. Ordena por distancia (más cercano primero)
   ↓
6. Retorna lista de solicitudes disponibles
   ↓
7. Muestra en ListView
```

---

## ✅ Validación de Formularios

```dart
// Validación básica
CustomTextField(
  label: 'Email',
  validator: (value) {
    if (value?.isEmpty ?? true) return 'Campo requerido';
    if (!value!.contains('@')) return 'Email inválido';
    return null; // Sin errores
  },
)

// En formulario
if (_formKey.currentState!.validate()) {
  // Todos los campos son válidos
  _submitForm();
}
```

---

## 🎨 Temas y Estilos

### Colores Principales
```dart
// Usuario
Colors.blue
Colors.blue.shade50

// Trabajador
Colors.orange
Colors.orange.shade50

// Estados
Colors.green (Aceptado)
Colors.red (Rechazado)
Colors.grey (No disponible)
```

### Tipografía
```dart
// Encabezados
fontSize: 24, fontWeight: FontWeight.bold

// Subtítulos
fontSize: 16, color: Colors.grey

// Etiquetas
fontSize: 14, fontWeight: FontWeight.w600

// Texto normal
fontSize: 14, color: Colors.black87
```

---

## 🧪 Testing Manual

### Caso 1: Usuario crea solicitud
1. Registra usuario "juan@test.com"
2. Login
3. Crea solicitud (Plomero)
4. Verificar que aparece en "Mis Solicitudes"

### Caso 2: Trabajador aplica
1. Registra trabajador "carlos@test.com" (Plomero)
2. Login
3. Marca disponibilidad
4. Debería ver solicitud de Juan
5. Aplica a solicitud
6. Login como Juan
7. Debería ver aplicación de Carlos
8. Acepta o rechaza

### Caso 3: Trabajador no coincide
1. Registra trabajador "maria@test.com" (Electricista)
2. Login
3. Marca disponibilidad
4. No debería ver solicitud de Plomero

---

## 🔧 Debugging

### Habilitar Logs
```bash
flutter run -v
```

### Logs en Código
```dart
print('DEBUG: Usuario ${user.nombre} registrado');
debugPrint('Estado: ${authService.isLoggedIn}');
```

### Inspeccionar Datos
```dart
final storage = Provider.of<StorageService>(context, listen: false);
print('Usuarios: ${storage.getUsers()}');
print('Trabajadores: ${storage.getWorkers()}');
print('Solicitudes: ${storage.getJobRequests()}');
```

---

## 📦 Compilación

### Debug
```bash
flutter build apk --debug
```

### Release
```bash
flutter build apk --release
flutter build ios --release
```

---

## 🚀 Deploy

### Play Store (Android)
1. Crear keystore
2. Configurar build.gradle
3. flutter build appbundle --release
4. Subir a Play Store Console

### App Store (iOS)
1. Configurar certificados
2. flutter build ios --release
3. Xcode Archive & Upload

---

## 📋 Checklist de Desarrollo

- [ ] Todas las pantallas implementadas
- [ ] Validación de formularios
- [ ] Manejo de errores
- [ ] Almacenamiento local
- [ ] Testing manual completado
- [ ] Documentación actualizada
- [ ] Código sin errores/warnings
- [ ] Performance optimizado

---

## 🎯 Próximas Características

### Fase 2
- [ ] Integración con Backend NestJS
- [ ] Autenticación JWT real
- [ ] Notificaciones push
- [ ] Chat en tiempo real

### Fase 3
- [ ] Geolocalización en tiempo real
- [ ] Calificaciones y reseñas
- [ ] Sistema de pagos
- [ ] Historial de trabajos

### Fase 4
- [ ] Análisis avanzado
- [ ] Machine Learning para matching
- [ ] Precios dinámicos
- [ ] Versión web

---

## 📞 Contacto

Para preguntas sobre el desarrollo, contacta al equipo de ChambaPE.

---

**Última actualización**: 23 de noviembre de 2025
**Versión de Flutter**: 3.0.0+
**Versión de Dart**: 3.0.0+