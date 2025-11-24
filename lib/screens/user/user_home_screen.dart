import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../widgets/common_widgets.dart';
import 'dart:math';

/// Home del Usuario - Ver solicitudes pendientes
class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({Key? key}) : super(key: key);

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Error')));
    }

    // Debug: Verificar solicitudes del usuario
    print('\n📱 UserHomeScreen - Cargando solicitudes para: ${user.nombre}');
    final allRequests = authService.storage.getJobRequests();
    print('   Total JobRequests en storage: ${allRequests.length}');
    final userRequests = allRequests.values.where((r) => r.usuarioId == user.id).toList();
    print('   JobRequests de este usuario: ${userRequests.length}');
    if (userRequests.isNotEmpty) {
      print('   Mis solicitudes:');
      for (var req in userRequests) {
        print('      - "${req.titulo}" (${req.estado})');
      }
    }

    // Obtener TODAS las solicitudes del usuario (no solo las que tienen aplicaciones)
    final myRequests = authService.storage.getJobRequests()
        .values
        .where((r) => r.usuarioId == user.id)
        .toList()
      ..sort((a, b) => b.fechaCreacion.compareTo(a.fechaCreacion)); // Más reciente primero
    
    print('   📋 Total solicitudes a mostrar: ${myRequests.length}\n');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Solicitudes'),
        backgroundColor: Colors.blue,
      ),
      drawer: _UserDrawer(user: user),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.blue.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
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
                          'Hola, ${user.nombre}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${myRequests.length} solicitud(es) creada(s)',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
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
            child: myRequests.isEmpty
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
                        const Text('No has creado solicitudes aún'),
                        const SizedBox(height: 24),
                        PrimaryButton(
                          label: 'Crear Nueva Solicitud',
                          onPressed: () async {
                            final result = await Navigator.pushNamed(context, '/create-job');
                            if (result == true && mounted) {
                              setState(() {}); // Recargar la lista
                            }
                          },
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: myRequests.length,
                    itemBuilder: (context, index) {
                      final jobRequest = myRequests[index];
                      
                      // Obtener aplicaciones para esta solicitud
                      final applications = authService.storage
                          .getApplicationsByJobRequestId(jobRequest.id)
                          .where((app) => app.estado == JobStatus.pendiente)
                          .toList();
                      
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
                                      color: Colors.blue.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.work_rounded,
                                      color: Colors.blue,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      jobRequest.titulo,
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(jobRequest.estado),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      _getStatusText(jobRequest.estado),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                jobRequest.descripcion,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey.shade700,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.engineering_rounded,
                                          size: 18,
                                          color: Colors.blue,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          jobRequest.profesionRequerida,
                                          style: const TextStyle(
                                            color: Colors.blue,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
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
                                          Icons.location_on_rounded,
                                          size: 18,
                                          color: Colors.grey,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${(jobRequest.radioBusqueda / 1000).toStringAsFixed(1)} km',
                                          style: TextStyle(
                                            color: Colors.grey.shade700,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              // Botón de cancelar para solicitudes pendientes
                              if (jobRequest.estado == JobStatus.pendiente) ...[
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () => _cancelRequest(context, jobRequest),
                                    icon: const Icon(Icons.cancel_outlined),
                                    label: const Text('Cancelar Solicitud'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.red,
                                      side: const BorderSide(color: Colors.red),
                                    ),
                                  ),
                                ),
                              ],
                              if (applications.isNotEmpty) ...[
                                const Divider(height: 20),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.people,
                                        color: Colors.green,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${applications.length} trabajador(es) aplicaron',
                                        style: const TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...applications.take(2).map((app) {
                                  final worker = authService.storage.getWorkerById(app.trabajadorId);
                                  if (worker == null) return const SizedBox.shrink();
                                  
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.blue,
                                      child: Text(
                                        worker.nombre[0].toUpperCase(),
                                        style: const TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    title: Text(worker.nombre),
                                    subtitle: Text(worker.profesion),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.check, color: Colors.green),
                                          onPressed: () => _acceptWorker(context, {
                                            'request': jobRequest,
                                            'worker': worker,
                                            'application': app,
                                            'distance': 0.0,
                                          }),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.close, color: Colors.red),
                                          onPressed: () => _rejectWorker(context, {
                                            'request': jobRequest,
                                            'worker': worker,
                                            'application': app,
                                          }),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                                if (applications.length > 2)
                                  TextButton(
                                    onPressed: () {
                                      // TODO: Mostrar todas las aplicaciones
                                    },
                                    child: Text('Ver todos (${applications.length})'),
                                  ),
                              ] else ...[
                                const Divider(height: 20),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(
                                        Icons.hourglass_empty,
                                        color: Colors.orange,
                                        size: 20,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Esperando trabajadores...',
                                        style: TextStyle(
                                          color: Colors.orange,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
              color: Colors.blue.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          backgroundColor: Colors.blue,
          onPressed: () async {
            final result = await Navigator.pushNamed(context, '/create-job');
            if (result == true && mounted) {
              setState(() {});
            }
          },
          icon: const Icon(Icons.add_rounded, size: 26),
          label: const Text(
            'Nueva Solicitud',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }

  // Funciones auxiliares para el UI
  Color _getStatusColor(JobStatus estado) {
    switch (estado) {
      case JobStatus.pendiente:
        return Colors.orange;
      case JobStatus.aceptada:
        return Colors.green;
      case JobStatus.rechazada:
        return Colors.red;
      case JobStatus.completada:
        return Colors.blue;
    }
  }

  String _getStatusText(JobStatus estado) {
    switch (estado) {
      case JobStatus.pendiente:
        return 'Pendiente';
      case JobStatus.aceptada:
        return 'Aceptada';
      case JobStatus.rechazada:
        return 'Rechazada';
      case JobStatus.completada:
        return 'Completada';
    }
  }

  void _acceptWorker(BuildContext context, Map<String, dynamic> job) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final application = job['application'] as JobApplication;
    
    // Actualizar estado de la aplicación
    final updatedApp = JobApplication(
      id: application.id,
      solicitudId: application.solicitudId,
      trabajadorId: application.trabajadorId,
      fechaAplicacion: application.fechaAplicacion,
      estado: JobStatus.aceptada,
      distancia: application.distancia,
    );

    await authService.storage.saveJobApplication(updatedApp);

    // Actualizar estado de la solicitud
    final request = job['request'] as JobRequest;
    final updatedRequest = JobRequest(
      id: request.id,
      usuarioId: request.usuarioId,
      titulo: request.titulo,
      descripcion: request.descripcion,
      profesionRequerida: request.profesionRequerida,
      habilidadesRequeridas: request.habilidadesRequeridas,
      latitud: request.latitud,
      longitud: request.longitud,
      radioBusqueda: request.radioBusqueda,
      fechaCreacion: request.fechaCreacion,
      estado: JobStatus.aceptada,
    );

    await authService.storage.saveJobRequest(updatedRequest);

    // Crear o obtener chat
    final worker = job['worker'] as Worker;
    final chat = await authService.getOrCreateChat(
      usuarioId: request.usuarioId,
      trabajadorId: worker.id,
      solicitudId: request.id,
    );

    if (context.mounted) {
      // Redirigir al chat
      Navigator.pushNamed(
        context,
        '/chat',
        arguments: {
          'chatId': chat.id,
          'otherUserName': worker.nombre,
          'isWorker': false,
        },
      );
      
      setState(() {});
    }
  }

  void _rejectWorker(BuildContext context, Map<String, dynamic> job) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final application = job['application'] as JobApplication;

    // Actualizar estado de la aplicación
    final updatedApp = JobApplication(
      id: application.id,
      solicitudId: application.solicitudId,
      trabajadorId: application.trabajadorId,
      fechaAplicacion: application.fechaAplicacion,
      estado: JobStatus.rechazada,
      distancia: application.distancia,
    );

    authService.storage.saveJobApplication(updatedApp);

    showAlertDialog(
      context,
      title: 'Solicitud Rechazada',
      message: 'La solicitud ha sido rechazada.',
      onPressed: () {
        setState(() {});
      },
    );
  }

  void _cancelRequest(BuildContext context, JobRequest request) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancelar Solicitud'),
        content: const Text('¿Estás seguro de que deseas cancelar esta solicitud de trabajo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () {
              final authService = Provider.of<AuthService>(context, listen: false);
              
              // Actualizar estado a rechazada (cancelada)
              final updatedRequest = JobRequest(
                id: request.id,
                usuarioId: request.usuarioId,
                titulo: request.titulo,
                descripcion: request.descripcion,
                profesionRequerida: request.profesionRequerida,
                habilidadesRequeridas: request.habilidadesRequeridas,
                latitud: request.latitud,
                longitud: request.longitud,
                radioBusqueda: request.radioBusqueda,
                fechaCreacion: request.fechaCreacion,
                estado: JobStatus.rechazada,
              );
              
              authService.storage.saveJobRequest(updatedRequest);
              
              Navigator.pop(dialogContext);
              setState(() {});
              
              showAlertDialog(
                context,
                title: 'Solicitud Cancelada',
                message: 'Tu solicitud ha sido cancelada exitosamente.',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Sí, Cancelar'),
          ),
        ],
      ),
    );
  }
}

/// Pantalla para crear una nueva solicitud de trabajo
class CreateJobScreen extends StatefulWidget {
  const CreateJobScreen({Key? key}) : super(key: key);

  @override
  State<CreateJobScreen> createState() => _CreateJobScreenState();
}

class _CreateJobScreenState extends State<CreateJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _profesionController = TextEditingController();
  final _habilidadesController = TextEditingController();
  double _radio = 5000; // 5 km por defecto
  bool _isLoading = false;

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _profesionController.dispose();
    _habilidadesController.dispose();
    super.dispose();
  }

  Future<void> _createJob() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final authService = Provider.of<AuthService>(context, listen: false);
      final user = authService.currentUser;

      if (user != null) {
        final habilidades = _habilidadesController.text
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();

        final jobRequest = JobRequest(
          id: '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(10000)}',
          usuarioId: user.id,
          titulo: _tituloController.text,
          descripcion: _descripcionController.text,
          profesionRequerida: _profesionController.text,
          habilidadesRequeridas: habilidades,
          latitud: user.latitud,
          longitud: user.longitud,
          radioBusqueda: _radio,
          fechaCreacion: DateTime.now(),
          estado: JobStatus.pendiente,
        );

        await authService.storage.saveJobRequest(jobRequest);

        // Debug: Verificar que se guardó
        print('\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        print('✅ JobRequest guardado: ${jobRequest.id}');
        print('   Usuario: ${user.nombre} (ID: ${user.id})');
        print('   Título: ${jobRequest.titulo}');
        print('   Profesión: ${jobRequest.profesionRequerida}');
        print('   Radio: ${jobRequest.radioBusqueda}m');
        print('   Estado: ${jobRequest.estado}');
        
        // Verificar que existe en storage
        final saved = authService.storage.getJobRequestById(jobRequest.id);
        print('   Verificación inmediata: ${saved != null ? "OK ✓" : "ERROR ✗"}');
        
        // Verificar todos los JobRequests en storage
        final allRequests = authService.storage.getJobRequests();
        print('   Total JobRequests en storage: ${allRequests.length}');
        if (allRequests.isNotEmpty) {
          print('   IDs en storage:');
          allRequests.forEach((id, req) {
            print('      - $id: "${req.titulo}" (${req.profesionRequerida})');
          });
        }
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');

        setState(() => _isLoading = false);

        if (mounted) {
          showAlertDialog(
            context,
            title: 'Solicitud Creada',
            message: 'Los trabajadores cercanos serán notificados.',
            onPressed: () {
              // El diálogo ya se cerró, solo regresamos al home
              Navigator.of(context).pop(true);
            },
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Solicitud'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                label: 'Título del Trabajo',
                hint: 'Ej: Reparación de tuberías',
                controller: _tituloController,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Campo requerido';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              CustomTextField(
                label: 'Descripción',
                hint: 'Detalles del trabajo',
                controller: _descripcionController,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Campo requerido';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              CustomTextField(
                label: 'Profesión Requerida',
                hint: 'Ej: Plomero',
                controller: _profesionController,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Campo requerido';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              CustomTextField(
                label: 'Habilidades Requeridas',
                hint: 'Separadas por coma',
                controller: _habilidadesController,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Campo requerido';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Radio de Búsqueda',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Slider(
                    value: _radio,
                    min: 1000,
                    max: 50000,
                    divisions: 49,
                    label: '${(_radio / 1000).toStringAsFixed(1)} km',
                    onChanged: (value) {
                      setState(() => _radio = value);
                    },
                  ),
                  Text(
                    '${(_radio / 1000).toStringAsFixed(1)} km',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Crear Solicitud',
                isLoading: _isLoading,
                onPressed: _createJob,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Drawer de navegación para usuario
class _UserDrawer extends StatelessWidget {
  final User user;

  const _UserDrawer({required this.user});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.blue, Colors.blueAccent],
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
                    user.nombre[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user.nombre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user.email,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.work),
            title: const Text('Mis Solicitudes'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Mi Perfil'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/user-profile');
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Historial'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/user-history');
            },
          ),
          ListTile(
            leading: const Icon(Icons.search),
            title: const Text('Buscar Trabajador'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/search-worker');
            },
          ),
          ListTile(
            leading: const Icon(Icons.chat),
            title: const Text('Mensajes'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/chat-list', arguments: {'isWorker': false});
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
            title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
            onTap: () {
              final authService = Provider.of<AuthService>(context, listen: false);
              authService.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
    );
  }
}
