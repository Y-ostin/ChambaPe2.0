import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/matching_service.dart';
import '../../widgets/common_widgets.dart';

/// Home del Trabajador - Ver solicitudes disponibles
class WorkerHomeScreen extends StatefulWidget {
  const WorkerHomeScreen({Key? key}) : super(key: key);

  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  late MatchingService _matchingService;
  Timer? _refreshTimer;
  int _previousJobCount = 0;
  bool _showNewJobNotification = false;

  @override
  void initState() {
    super.initState();
    final authService = Provider.of<AuthService>(context, listen: false);
    _matchingService = MatchingService(authService.storage);
    
    // Inicializar contador de trabajos
    final worker = authService.currentWorker;
    if (worker != null) {
      _previousJobCount = _matchingService.getAvailableJobsForWorker(worker).length;
    }
    
    // Configurar timer para auto-refresh cada 5 segundos
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        _checkForNewJobs();
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _checkForNewJobs() {
    final authService = Provider.of<AuthService>(context, listen: false);
    final worker = authService.currentWorker;
    
    if (worker != null) {
      print('🔍 Revisando nuevas solicitudes...');
      print('   Trabajador: ${worker.nombre}');
      print('   Profesión: ${worker.profesion}');
      print('   Disponibilidad: ${worker.disponibilidad}');
      
      final currentJobCount = _matchingService.getAvailableJobsForWorker(worker).length;
      
      print('   Solicitudes disponibles: $currentJobCount (anterior: $_previousJobCount)');
      
      if (currentJobCount > _previousJobCount) {
        // Hay nuevas solicitudes
        setState(() {
          _showNewJobNotification = true;
        });
        
        print('   ✅ ¡${currentJobCount - _previousJobCount} NUEVA(S) SOLICITUD(ES)!');
        
        // Mostrar SnackBar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.notifications_active, color: Colors.white),
                const SizedBox(width: 12),
                Text('¡${currentJobCount - _previousJobCount} nueva(s) solicitud(es)!'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        _previousJobCount = currentJobCount;
      } else if (currentJobCount < _previousJobCount) {
        // Se redujo el número (alguien aplicó)
        print('   ℹ️ Solicitudes reducidas (alguien aplicó)');
        _previousJobCount = currentJobCount;
      }
      
      // Refrescar UI
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final worker = authService.currentWorker;

    if (worker == null) {
      return const Scaffold(body: Center(child: Text('Error')));
    }

    final availableJobs = _matchingService.getAvailableJobsForWorker(worker);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Solicitudes Disponibles'),
            if (_showNewJobNotification && availableJobs.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${availableJobs.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.refresh),
                if (_showNewJobNotification)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              setState(() {
                _showNewJobNotification = false;
              });
              _checkForNewJobs();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              _refreshTimer?.cancel();
              authService.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      drawer: _WorkerDrawer(worker: worker),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade400, Colors.orange.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.engineering_rounded,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hola, ${worker.nombre}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                worker.profesion,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: worker.disponibilidad == AvailabilityStatus.disponible
                              ? Colors.green
                              : Colors.grey.shade700,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: (worker.disponibilidad == AvailabilityStatus.disponible
                                      ? Colors.green
                                      : Colors.grey.shade700)
                                  .withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              worker.disponibilidad == AvailabilityStatus.disponible
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              worker.disponibilidad == AvailabilityStatus.disponible
                                  ? 'Disponible'
                                  : 'No disponible',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.work_outline_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${availableJobs.length} solicitud(es) disponible(s)',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: availableJobs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text('No hay solicitudes disponibles en tu área'),
                        const SizedBox(height: 16),
                        if (worker.disponibilidad != AvailabilityStatus.disponible)
                          const Text(
                            'Recuerda marcar tu disponibilidad',
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: availableJobs.length,
                    itemBuilder: (context, index) {
                      final job = availableJobs[index];
                      final request = job['request'] as JobRequest;
                      final distance = job['distance'] as double;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.work_rounded,
                                      color: Colors.orange,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      request.titulo,
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                request.descripcion,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey.shade700,
                                  height: 1.4,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on_rounded,
                                          size: 18,
                                          color: Colors.orange,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${(distance / 1000).toStringAsFixed(2)} km',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.orange,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.engineering_rounded,
                                          size: 18,
                                          color: Colors.grey,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          request.profesionRequerida,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              SizedBox(
                                width: double.infinity,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.green.withValues(alpha: 0.3),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: ElevatedButton(
                                    onPressed: () {
                                      _applyForJob(context, request, worker, distance);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.check_circle_rounded, size: 22),
                                        SizedBox(width: 8),
                                        Text(
                                          'Aplicar Ahora',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          backgroundColor: Colors.orange,
          onPressed: () {
            Navigator.pushNamed(context, '/worker-availability');
          },
          icon: const Icon(Icons.edit_calendar_rounded, size: 24),
          label: const Text(
            'Disponibilidad',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }

  void _applyForJob(
    BuildContext context,
    JobRequest request,
    Worker worker,
    double distance,
  ) {
    final authService = Provider.of<AuthService>(context, listen: false);

    final application = JobApplication(
      id: '${DateTime.now().millisecondsSinceEpoch}_app',
      solicitudId: request.id,
      trabajadorId: worker.id,
      fechaAplicacion: DateTime.now(),
      estado: JobStatus.pendiente,
      distancia: distance,
    );

    authService.storage.saveJobApplication(application);

    showAlertDialog(
      context,
      title: 'Aplicación Enviada',
      message: 'Tu aplicación ha sido enviada. Espera la respuesta del usuario.',
      onPressed: () {
        setState(() {});
      },
    );
  }
}

/// Pantalla para editar disponibilidad del trabajador
class WorkerAvailabilityScreen extends StatefulWidget {
  const WorkerAvailabilityScreen({Key? key}) : super(key: key);

  @override
  State<WorkerAvailabilityScreen> createState() => _WorkerAvailabilityScreenState();
}

class _WorkerAvailabilityScreenState extends State<WorkerAvailabilityScreen> {
  late AvailabilityStatus _selectedStatus;

  @override
  void initState() {
    super.initState();
    final authService = Provider.of<AuthService>(context, listen: false);
    _selectedStatus = authService.currentWorker?.disponibilidad ??
        AvailabilityStatus.noDisponible;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Disponibilidad'),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Estás disponible hoy?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            _buildAvailabilityOption(
              status: AvailabilityStatus.disponible,
              title: 'Disponible',
              subtitle: 'Puedo aceptar trabajos hoy',
              icon: Icons.check_circle,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            _buildAvailabilityOption(
              status: AvailabilityStatus.noDisponible,
              title: 'No Disponible',
              subtitle: 'No puedo aceptar trabajos hoy',
              icon: Icons.cancel,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            _buildAvailabilityOption(
              status: AvailabilityStatus.enTrabajo,
              title: 'En Trabajo',
              subtitle: 'Estoy trabajando en este momento',
              icon: Icons.access_time,
              color: Colors.orange,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                label: 'Guardar Disponibilidad',
                backgroundColor: Colors.orange,
                onPressed: _saveAvailability,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailabilityOption({
    required AvailabilityStatus status,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedStatus == status;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedStatus = status);
      },
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                icon,
                size: 40,
                color: color,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? color : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.radio_button_checked,
                  color: color,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveAvailability() async {
    final authService = Provider.of<AuthService>(context, listen: false);

    await authService.updateWorkerAvailability(_selectedStatus);

    if (mounted) {
      showAlertDialog(
        context,
        title: 'Disponibilidad Actualizada',
        message: 'Tu disponibilidad ha sido actualizada.',
        onPressed: () {
          Navigator.pop(context);
        },
      );
    }
  }
}

class _WorkerDrawer extends StatelessWidget {
  final Worker worker;

  const _WorkerDrawer({required this.worker});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade400, Colors.orange.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Text(
                    worker.nombre[0].toUpperCase(),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  worker.nombre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  worker.email,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: worker.disponibilidad == AvailabilityStatus.disponible
                        ? Colors.green
                        : Colors.grey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.circle,
                        size: 8,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        worker.disponibilidad == AvailabilityStatus.disponible
                            ? 'Disponible'
                            : 'No Disponible',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.work),
            title: const Text('Solicitudes'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Mi Perfil'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/worker-profile');
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Trabajos Realizados'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/worker-jobs-history');
            },
          ),
          ListTile(
            leading: const Icon(Icons.chat),
            title: const Text('Mensajes'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/chat-list', arguments: {'isWorker': true});
            },
          ),
          const Divider(),
          ListTile(
            leading: Icon(
              Icons.check_circle,
              color: worker.disponibilidad == AvailabilityStatus.disponible
                  ? Colors.green
                  : Colors.grey,
            ),
            title: const Text('Marcar Disponible'),
            onTap: () async {
              Navigator.pop(context);
              await authService.updateWorkerAvailability(AvailabilityStatus.disponible);
              if (context.mounted) {
                showAlertDialog(
                  context,
                  title: 'Disponibilidad Actualizada',
                  message: 'Ahora estás marcado como disponible.',
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.cancel,
              color: worker.disponibilidad == AvailabilityStatus.disponible
                  ? Colors.grey
                  : Colors.red,
            ),
            title: const Text('Marcar No Disponible'),
            onTap: () async {
              Navigator.pop(context);
              await authService.updateWorkerAvailability(AvailabilityStatus.noDisponible);
              if (context.mounted) {
                showAlertDialog(
                  context,
                  title: 'Disponibilidad Actualizada',
                  message: 'Ahora estás marcado como no disponible.',
                );
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Ajustes'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/settings');
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Cerrar Sesión',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {
              authService.logout();
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
          ),
        ],
      ),
    );
  }
}
