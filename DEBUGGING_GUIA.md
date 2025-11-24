# Guía de Debugging - Problemas Actuales

## 🐛 Problemas Reportados

### 1. Solicitudes No Llegan al Trabajador / No se Guardan
**Síntoma**: Al crear un trabajo, la solicitud no se guarda o no aparece para el trabajador.

### 2. Login de Trabajador No Navega
**Síntoma**: Al hacer login como trabajador, no cambia de pantalla automáticamente.

---

## ✅ Soluciones Implementadas

### Problema 1: Login de Trabajador
**Cambio**: Agregada navegación explícita después del login exitoso.

**Antes**:
```dart
// Solo mostraba error si fallaba
// No navegaba si tenía éxito
```

**Ahora**:
```dart
} else {
  // Login exitoso - navegar al home del trabajador
  if (mounted) {
    print('✅ Login trabajador exitoso - navegando a /worker-home');
    Navigator.pushReplacementNamed(context, '/worker-home');
  }
}
```

**Archivo**: `lib/screens/auth/worker_auth_screens.dart`

---

### Problema 2: Logs de Debug Mejorados

Ahora hay logs completos en **Console de Chrome (F12)**:

#### Al Crear Solicitud (Usuario):
```
══════════════════════════════════════
✅ JobRequest guardado: 1732398765432_1234
   Usuario: María García (ID: 1732398760000_1234)
   Título: Reparar puerta
   Profesión: Carpintería
   Radio: 5000m
   Estado: JobStatus.pendiente
   Verificación inmediata: OK ✓
   Total JobRequests en storage: 1
   IDs en storage:
      - 1732398765432_1234: "Reparar puerta" (Carpintería)
══════════════════════════════════════
```

#### Al Cargar UserHomeScreen:
```
📱 UserHomeScreen - Cargando solicitudes para: María García
   Total JobRequests en storage: 1
   JobRequests de este usuario: 1
   Mis solicitudes:
      - "Reparar puerta" (JobStatus.pendiente)
   Solicitudes con aplicaciones pendientes: 0
```

#### Al Buscar Matches (Trabajador):
```
🔍 Revisando nuevas solicitudes...
   Trabajador: Juan Pérez
   Profesión: Carpintería
   Disponibilidad: AvailabilityStatus.disponible

📋 MATCHING para trabajador: Juan Pérez
   Total JobRequests en storage: 1
   Total JobApplications en storage: 0
   
   Evaluando: "Reparar puerta" (Carpintería)
      Distancia: 0.50km (radio: 5.00km)
      🔍 Match profesión: "Carpintería" vs "Carpintería" = ✓
      ✅ MATCH! Agregando a lista
   
   📊 Total matches: 1
```

---

## 🧪 Pasos de Testing

### Test 1: Verificar que la Solicitud se Guarda

1. **Abrir Chrome DevTools** (F12) → Pestaña **Console**
2. Login como **usuario**
3. Click en **"+"** (crear solicitud)
4. Completar formulario:
   ```
   Título: Prueba de guardado
   Descripción: Testing
   Profesión: Carpintería
   Habilidades: test
   Radio: 5 km
   ```
5. Click **"Crear Solicitud"**
6. **Revisar Console** - debe aparecer:
   ```
   ✅ JobRequest guardado: ...
   Verificación inmediata: OK ✓
   Total JobRequests en storage: 1 (o más)
   ```

7. Click **"OK"** en el diálogo
8. **Revisar Console nuevamente** - debe aparecer:
   ```
   📱 UserHomeScreen - Cargando solicitudes para: ...
   JobRequests de este usuario: 1 (o más)
   ```

**✅ Si ves estos logs**: La solicitud SÍ se guardó correctamente.

**❌ Si NO ves "Verificación inmediata: OK ✓"**: Hay problema de guardado.

---

### Test 2: Verificar Login de Trabajador

1. **Cerrar sesión** si estás logueado
2. Seleccionar **"Soy Trabajador"**
3. Click **"Iniciar Sesión"**
4. Ingresar credenciales
5. Click **"Iniciar Sesión"**
6. **Revisar Console**:
   ```
   ✅ Login trabajador exitoso - navegando a /worker-home
   ```

7. **Verificar UI**: Debe cambiar automáticamente a WorkerHomeScreen

**✅ Si cambia automáticamente**: Problema resuelto.

**❌ Si NO cambia**: Copiar y pegar console completo para diagnóstico.

---

### Test 3: Verificar que Trabajador Recibe Solicitud

**Requisitos previos**:
- Trabajador debe estar **"Disponible"**
- Profesión del trabajador debe **coincidir** con la solicitud

**Pasos**:

1. **Ventana A - Trabajador**:
   - Login como trabajador
   - Marcar disponibilidad: **"Disponible"**
   - Ir a home
   - Abrir Console (F12)

2. **Ventana B - Usuario**:
   - Login como usuario
   - Crear solicitud con **misma profesión** que el trabajador
   - Observar console

3. **Ventana A - Trabajador** (revisar después de 5 segundos):
   - Debe aparecer en Console:
     ```
     🔍 Revisando nuevas solicitudes...
     📋 MATCHING para trabajador: ...
     Total JobRequests en storage: X
     Evaluando: "..." (...)
     ✅ MATCH! Agregando a lista
     📊 Total matches: 1
     ✅ ¡1 NUEVA(S) SOLICITUD(ES)!
     ```
   - Debe aparecer SnackBar verde
   - Debe aparecer card con la solicitud

---

## 🔍 Diagnóstico de Problemas

### Problema: "Total JobRequests en storage: 0"

**Causa**: La solicitud no se guardó en SharedPreferences.

**Solución**:
1. Abrir DevTools → Application → Local Storage
2. Buscar clave `flutter.job_requests`
3. Si no existe o está vacío:
   - Cerrar app
   - Limpiar cache: Ctrl+Shift+Del
   - Recargar: Ctrl+R
   - Intentar de nuevo

---

### Problema: "JobRequests de este usuario: 0" pero hay solicitudes en storage

**Causa**: El `usuarioId` no coincide.

**Diagnóstico**:
```
✅ JobRequest guardado: ...
   Usuario: María García (ID: 1732398760000_1234)  ← Este ID

📱 UserHomeScreen - Cargando solicitudes para: María García
   Total JobRequests en storage: 1
   JobRequests de este usuario: 0  ← No encuentra coincidencia
```

**Verificar en Console**:
- El ID del usuario al crear
- El ID del usuario al cargar home
- Deben ser **idénticos**

**Solución temporal**:
1. Logout
2. Login nuevamente
3. Crear solicitud
4. El problema debería desaparecer

---

### Problema: "Total matches: 0" pero hay solicitudes

**Causas posibles**:

1. **Profesión no coincide**:
   ```
   🔍 Match profesión: "Carpintería" vs "carpintero" = ✗
   ```
   **Solución**: Usar exactamente el mismo nombre

2. **Trabajador no disponible**:
   ```
   ❌ Trabajador no disponible: AvailabilityStatus.noDisponible
   ```
   **Solución**: Marcar como "Disponible"

3. **Fuera de radio**:
   ```
   Distancia: 6.20km (radio: 5.00km)
   ❌ Fuera de rango
   ```
   **Solución**: Aumentar radio de búsqueda

---

## 📊 Datos de Prueba Recomendados

### Usuario de Prueba
```
Nombre: Test User
Email: user@test.com
Contraseña: 123456
```

### Trabajador de Prueba
```
Nombre: Test Worker
Email: worker@test.com
Contraseña: 123456
Profesión: Carpintería  ← IMPORTANTE
DNI: 12345678
Certificado: certificado.pdf (nombre limpio)
```

### Solicitud de Prueba
```
Título: Reparar mueble
Descripción: Necesito reparar un mueble de madera
Profesión: Carpintería  ← Igual que el trabajador
Habilidades: madera, herramientas
Radio: 10 km
```

---

## 🚨 Reporte de Problema

Si después de seguir esta guía el problema persiste, reportar con:

1. **Screenshot del Console completo** (desde crear solicitud hasta buscar match)
2. **¿Qué logs aparecen?**
   - ✅ "JobRequest guardado"?
   - ✅ "Verificación inmediata: OK ✓"?
   - ✅ "Total JobRequests en storage: X"?
   - ✅ "MATCHING para trabajador"?
3. **¿Qué NO aparece en la UI?**
   - Usuario: ¿Solicitud en "Mis Solicitudes"?
   - Trabajador: ¿Card de solicitud?
   - Trabajador: ¿SnackBar verde?
4. **Datos usados**:
   - Profesión trabajador: _______
   - Profesión solicitud: _______
   - Disponibilidad: _______

---

## ✅ Checklist de Verificación

Antes de reportar problema:

- [ ] Console de Chrome abierto (F12)
- [ ] Logs de "JobRequest guardado" aparecen
- [ ] "Verificación inmediata: OK ✓" aparece
- [ ] "Total JobRequests en storage: X" > 0
- [ ] Trabajador está "Disponible"
- [ ] Profesión trabajador = Profesión solicitud
- [ ] Radio de búsqueda >= 5 km
- [ ] Login de trabajador navega automáticamente

---

## 🎯 Resultado Esperado

### Al Crear Solicitud:
```
✅ Console muestra guardado exitoso
✅ Dialog "Solicitud Creada" aparece
✅ Regresa a UserHomeScreen (NO cierra sesión)
✅ Console muestra "JobRequests de este usuario: 1+"
```

### Al Login Trabajador:
```
✅ Console muestra "Login trabajador exitoso"
✅ Navega automáticamente a WorkerHomeScreen
✅ NO necesita copiar/pegar URL
```

### Después de 5 segundos (Trabajador):
```
✅ Console muestra "MATCHING para trabajador"
✅ Console muestra "Total matches: 1+"
✅ SnackBar verde aparece
✅ Card de solicitud visible
```
