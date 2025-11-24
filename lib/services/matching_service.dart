import 'dart:math';
import '../models/models.dart';
import 'auth_service.dart';

/// Servicio de matching entre trabajadores y solicitudes
class MatchingService {
  final StorageService storage;

  MatchingService(this.storage);

  /// Calcula la distancia entre dos puntos geográficos usando la fórmula de Haversine
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371000; // en metros
    
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) *
        sin(dLon / 2) * sin(dLon / 2);
    
    final c = 2 * asin(sqrt(a));
    
    return earthRadius * c;
  }

  double _toRad(double degree) {
    return degree * pi / 180;
  }

  /// Verifica si un trabajador coincide con los requisitos de una solicitud
  bool _matchesRequirements(Worker worker, JobRequest jobRequest) {
    // Normalizar profesiones (quitar tildes, espacios, lowercase)
    String normalize(String text) {
      return text
          .toLowerCase()
          .trim()
          .replaceAll('á', 'a')
          .replaceAll('é', 'e')
          .replaceAll('í', 'i')
          .replaceAll('ó', 'o')
          .replaceAll('ú', 'u')
          .replaceAll(RegExp(r'\s+'), ''); // Quitar todos los espacios
    }
    
    final workerProf = normalize(worker.profesion);
    final requestProf = normalize(jobRequest.profesionRequerida);
    
    // Verificar si la profesión coincide (flexible)
    final profesionMatch = workerProf.contains(requestProf) || 
                          requestProf.contains(workerProf);

    print('      🔍 Match profesión: "${worker.profesion}" -> "$workerProf" vs "${jobRequest.profesionRequerida}" -> "$requestProf" = ${profesionMatch ? "✓" : "✗"}');
    
    return profesionMatch;
  }

  /// Obtiene las solicitudes disponibles para un trabajador
  List<Map<String, dynamic>> getAvailableJobsForWorker(Worker worker) {
    final jobRequests = storage.getJobRequests();
    final jobApplications = storage.getJobApplications();
    
    print('📋 MATCHING para trabajador: ${worker.nombre}');
    print('   Total JobRequests en storage: ${jobRequests.length}');
    print('   Total JobApplications en storage: ${jobApplications.length}');
    
    final availableJobs = <Map<String, dynamic>>[];

    for (var request in jobRequests.values) {
      print('   Evaluando: "${request.titulo}" (${request.profesionRequerida})');
      
      // Solo considerar solicitudes pendientes
      if (request.estado != JobStatus.pendiente) {
        print('      ❌ Estado no pendiente: ${request.estado}');
        continue;
      }

      // Verificar si el trabajador ya ha aplicado
      final alreadyApplied = jobApplications.values.any(
        (app) => app.solicitudId == request.id && 
                app.trabajadorId == worker.id
      );
      
      if (alreadyApplied) {
        print('      ❌ Ya aplicó a esta solicitud');
        continue;
      }

      // Calcular distancia
      final distance = _calculateDistance(
        worker.latitud,
        worker.longitud,
        request.latitud,
        request.longitud,
      );
      
      print('      Distancia: ${(distance/1000).toStringAsFixed(2)}km (radio: ${(request.radioBusqueda/1000).toStringAsFixed(2)}km)');

      // Verificar si está dentro del radio de búsqueda
      if (distance > request.radioBusqueda) {
        print('      ❌ Fuera de rango');
        continue;
      }

      // Verificar si coincide con los requisitos
      if (!_matchesRequirements(worker, request)) {
        print('      ❌ No coincide profesión');
        continue;
      }

      // Verificar disponibilidad del trabajador
      if (worker.disponibilidad != AvailabilityStatus.disponible) {
        print('      ❌ Trabajador no disponible: ${worker.disponibilidad}');
        continue;
      }

      print('      ✅ MATCH! Agregando a lista');
      
      availableJobs.add({
        'request': request,
        'distance': distance,
        'usuario': storage.getUserById(request.usuarioId),
      });
    }

    // Ordenar por distancia (más cercano primero)
    availableJobs.sort((a, b) => (a['distance'] as double)
        .compareTo(b['distance'] as double));

    print('   📊 Total matches: ${availableJobs.length}');
    
    return availableJobs;
  }

  /// Obtiene las solicitudes que están esperando respuesta de trabajadores
  List<Map<String, dynamic>> getPendingJobsForUser(User user) {
    final requests = storage.getJobRequests()
        .values
        .where((r) => r.usuarioId == user.id && r.estado == JobStatus.pendiente)
        .toList();

    final result = <Map<String, dynamic>>[];

    for (var request in requests) {
      final applications = storage.getApplicationsByJobRequestId(request.id)
          .where((app) => app.estado == JobStatus.pendiente)
          .toList();

      for (var app in applications) {
        final worker = storage.getWorkerById(app.trabajadorId);
        if (worker != null) {
          result.add({
            'request': request,
            'application': app,
            'worker': worker,
            'distance': app.distancia,
          });
        }
      }
    }

    return result;
  }

  /// Obtiene las aplicaciones de un trabajador
  List<Map<String, dynamic>> getApplicationsForWorker(Worker worker) {
    final applications = storage.getApplicationsByWorkerId(worker.id);
    
    final result = <Map<String, dynamic>>[];

    for (var app in applications) {
      final request = storage.getJobRequestById(app.solicitudId);
      final user = request != null ? storage.getUserById(request.usuarioId) : null;

      if (request != null && user != null) {
        result.add({
          'application': app,
          'request': request,
          'user': user,
          'distance': app.distancia,
        });
      }
    }

    return result;
  }
}
