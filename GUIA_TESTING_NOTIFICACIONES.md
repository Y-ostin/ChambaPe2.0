# Guía de Testing - Sistema de Notificaciones

## 🐛 Problemas Corregidos

### 1. Cierre de Sesión Automático
- **Causa**: `showAlertDialog` hacía doble `Navigator.pop()`
- **Solución**: Usar `dialogContext` en el diálogo y un solo `pop` en el callback

### 2. Solicitudes No Llegan al Trabajador
- **Causa posible 1**: Profesión no coincide (case-sensitive o nombres diferentes)
- **Causa posible 2**: Trabajador no está "Disponible"
- **Causa posible 3**: Distancia fuera del radio de búsqueda
- **Solución**: Logs de debug agregados para identificar el problema exacto

---

## 📝 Pasos para Testing Completo

### Preparación: Registrar Usuarios

#### Paso 1: Registrar Trabajador
1. Ejecutar app: `flutter run -d chrome`
2. Seleccionar **"Soy Trabajador"**
3. Click **"Registrarse"**
4. Completar formulario:
   ```
   Nombre: Juan Pérez
   Email: juan@test.com
   Teléfono: 987654321
   DNI: 12345678
   Contraseña: 123456
   ```
5. **Seleccionar profesión** (click en uno de los 4 íconos):
   - ✅ **Carpintería** (recomendado para testing)
   - O Gasfitería
   - O Limpieza  
   - O Cocina

6. **Cargar certificado** (cualquier archivo PDF/imagen)
7. Click **"Registrarse"**
8. Si el certificado es válido → Login exitoso
9. Cerrar sesión (botón logout)

#### Paso 2: Registrar Usuario
1. En pantalla inicial, seleccionar **"Soy Usuario"**
2. Click **"Registrarse"**
3. Completar formulario:
   ```
   Nombre: María García
   Email: maria@test.com
   Teléfono: 912345678
   Contraseña: 123456
   ```
4. Click **"Registrarse"**
5. Login exitoso
6. Cerrar sesión

---

### Test Principal: Crear Solicitud y Recibir Notificación

#### IMPORTANTE: Usar 2 ventanas/tabs del navegador

**Ventana A - Trabajador:**
1. Abrir Chrome → `http://localhost:XXXX`
2. Login como trabajador (juan@test.com / 123456)
3. **Marcar disponibilidad**:
   - Click en botón flotante naranja (abajo derecha)
   - Seleccionar **"Disponible"**
   - Click **"Guardar Disponibilidad"**
4. Regresar al home
5. **Abrir DevTools** (F12) → pestaña **Console**
6. Dejar esta ventana abierta

**Ventana B - Usuario:**
1. Abrir otra pestaña Chrome → `http://localhost:XXXX`
2. Login como usuario (maria@test.com / 123456)
3. Click botón **"+"** (crear solicitud)
4. Completar formulario:
   ```
   Título: Reparar puerta
   Descripción: Necesito reparar la puerta del baño
   Profesión Requerida: Carpintería  ← IMPORTANTE: mismo que el trabajador
   Habilidades: madera, herramientas
   Radio de Búsqueda: 5.0 km (o más)
   ```
5. Click **"Crear Solicitud"**
6. **Revisar Console (F12)**:
   ```
   ✅ JobRequest guardado: 1732398765432_1234
      Usuario: María García
      Título: Reparar puerta
      Profesión: Carpintería
      Radio: 5000m
      Verificación storage: OK ✓
   ```
7. Click **"OK"** en el diálogo
8. **VERIFICAR**: NO se cierra la sesión, sigues en UserHomeScreen ✅

**Ventana A - Trabajador (revisar dentro de 5 segundos):**
1. Observar Console:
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
      
      Solicitudes disponibles: 1 (anterior: 0)
      ✅ ¡1 NUEVA(S) SOLICITUD(ES)!
   ```

2. **VERIFICAR UI**:
   - ✅ SnackBar verde aparece: "¡1 nueva(s) solicitud(es)!"
   - ✅ Badge rojo en AppBar: `[1]`
   - ✅ Punto rojo en botón refresh
   - ✅ Card de solicitud visible con:
     - Título: "Reparar puerta"
     - Descripción: "Necesito reparar la puerta del baño"
     - Distancia: ~0.50 km
     - Profesión: Carpintería
     - Botón: "Aplicar Ahora"

---

## 🔍 Diagnóstico de Problemas

### Si NO aparece la solicitud en el trabajador:

#### Check 1: Profesión
**En Console del trabajador, buscar:**
```
🔍 Match profesión: "Carpintería" vs "carpintero" = ✗
```

**Problema**: Los nombres no coinciden exactamente.

**Solución**: 
- Asegúrate de usar **exactamente** el mismo nombre de profesión
- Opciones válidas del trabajador:
  - Carpintería
  - Gasfitería
  - Limpieza
  - Cocina

**IMPORTANTE**: Al crear solicitud como usuario, escribe **exactamente** una de estas 4 opciones.

---

#### Check 2: Disponibilidad
**En Console del trabajador, buscar:**
```
🔍 Revisando nuevas solicitudes...
   Disponibilidad: AvailabilityStatus.noDisponible
   ❌ Trabajador no disponible: AvailabilityStatus.noDisponible
```

**Problema**: El trabajador NO está marcado como "Disponible".

**Solución**:
1. Click en botón flotante naranja
2. Seleccionar **"Disponible"** (verde)
3. Guardar

---

#### Check 3: Distancia
**En Console del trabajador, buscar:**
```
Distancia: 6.20km (radio: 5.00km)
❌ Fuera de rango
```

**Problema**: El trabajador está muy lejos del usuario.

**Solución**:
- Al crear solicitud, aumentar el **Radio de Búsqueda** a 10km o más
- O: Cambiar las coordenadas de prueba (ambos usan latitud/longitud simuladas actualmente)

---

#### Check 4: JobRequest no guardado
**En Console del usuario, al crear solicitud:**
```
Verificación storage: ERROR ✗
```

**Problema**: El JobRequest no se guardó en SharedPreferences.

**Solución**:
1. Cerrar la app
2. Limpiar cache del navegador (Ctrl+Shift+Del)
3. Volver a ejecutar: `flutter run -d chrome`
4. Repetir proceso

---

### Si la sesión se SIGUE cerrando:

**Verificar en Console del navegador:**
```
Error: Navigator operation requested with a context that does not include a Navigator
```

**Solución**:
1. Verificar que `showAlertDialog` usa `dialogContext`
2. Verificar que el callback solo hace 1 `pop()`

**Código correcto en `common_widgets.dart`:**
```dart
builder: (dialogContext) => AlertDialog(
  actions: [
    ElevatedButton(
      onPressed: () {
        Navigator.of(dialogContext).pop(); // Solo esto
        onPressed?.call();
      },
```

**Código correcto en `user_home_screen.dart`:**
```dart
onPressed: () {
  Navigator.of(context).pop(true); // Solo esto
},
```

---

## ✅ Checklist de Verificación Final

Antes de reportar un problema, verificar:

- [ ] Trabajador está marcado como **"Disponible"** (verde)
- [ ] Profesión del trabajador = Profesión solicitada (case-sensitive)
- [ ] Radio de búsqueda >= 5 km
- [ ] Console del navegador muestra logs de debug
- [ ] Al crear solicitud: "Verificación storage: OK ✓"
- [ ] No hay errores en Console (rojo)
- [ ] Usuario NO cierra sesión al crear solicitud
- [ ] Trabajador ve SnackBar verde en menos de 5 segundos

---

## 🎯 Resultado Esperado

### Al crear solicitud (Usuario):
```
✅ JobRequest guardado
✅ Diálogo aparece
✅ Click OK cierra diálogo
✅ Regresa a UserHomeScreen
✅ Sesión sigue activa
```

### Después de 5 segundos (Trabajador):
```
✅ Console muestra "MATCHING para trabajador..."
✅ Console muestra "✅ MATCH! Agregando a lista"
✅ SnackBar verde aparece
✅ Badge rojo [1] en AppBar
✅ Punto rojo en refresh
✅ Card de solicitud visible
```

---

## 🚨 Errores Comunes

### 1. "Total JobRequests en storage: 0"
**Causa**: El usuario no guardó correctamente la solicitud.
**Revisar**: Console del usuario al crear → debe decir "OK ✓"

### 2. "Total matches: 0" pero hay solicitudes
**Causa**: Una de las validaciones falló.
**Revisar**: Los logs muestran cuál (profesión, distancia, disponibilidad)

### 3. No aparece el SnackBar
**Causa**: El timer no está corriendo.
**Revisar**: Refrescar manualmente con el botón refresh (icono)

### 4. Badge muestra [0] pero hay solicitud
**Causa**: El trabajador ya aplicó a esa solicitud.
**Solución**: Crear otra solicitud nueva desde el usuario

---

## 📞 Reporte de Bug

Si después de todo esto no funciona, reportar con:

1. **Screenshot del Console del Usuario** al crear solicitud
2. **Screenshot del Console del Trabajador** después de 5 segundos
3. **Datos usados**:
   - Profesión del trabajador: ___________
   - Profesión solicitada: ___________
   - Disponibilidad del trabajador: ___________
   - Radio de búsqueda: ___________

---

## 🎉 Testing Exitoso

Si todo funciona:

1. Probar crear múltiples solicitudes
2. Probar con diferentes profesiones
3. Probar cambiar disponibilidad del trabajador
4. Probar aplicar a solicitud (debe desaparecer de la lista)
5. Probar aceptar/rechazar aplicación (desde usuario)

¡El sistema de notificaciones está funcionando! 🚀
