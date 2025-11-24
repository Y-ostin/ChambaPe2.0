import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';

/// Pantalla de trabajos realizados del trabajador
class WorkerJobsHistoryScreen extends StatelessWidget {
  const WorkerJobsHistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final worker = authService.currentWorker;

    if (worker == null) {
      return const Scaffold(body: Center(child: Text('Error')));
    }

    final allApplications = authService.storage
        .getApplicationsByWorkerId(worker.id)
      ..sort((a, b) => b.fechaAplicacion.compareTo(a.fechaAplicacion));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trabajos Realizados'),
        backgroundColor: Colors.orange,
      ),
      body: allApplications.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.work_off, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No tienes trabajos en tu historial',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: allApplications.length,
              itemBuilder: (context, index) {
                final application = allApplications[index];
                final request = authService.storage.getJobRequestById(application.solicitudId);
                final user = request != null
                    ? authService.storage.getUserById(request.usuarioId)
                    : null;

                if (request == null || user == null) {
                  return const SizedBox.shrink();
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ExpansionTile(
                    leading: _StatusIcon(estado: application.estado),
                    title: Text(
                      request.titulo,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(application.fechaAplicacion),
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(application.estado).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _getStatusText(application.estado),
                            style: TextStyle(
                              fontSize: 12,
                              color: _getStatusColor(application.estado),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _DetailRow(
                              icon: Icons.person,
                              label: 'Cliente',
                              value: user.nombre,
                            ),
                            _DetailRow(
                              icon: Icons.description,
                              label: 'Descripción',
                              value: request.descripcion,
                            ),
                            _DetailRow(
                              icon: Icons.engineering,
                              label: 'Profesión',
                              value: request.profesionRequerida,
                            ),
                            _DetailRow(
                              icon: Icons.location_on,
                              label: 'Distancia',
                              value: '${(application.distancia / 1000).toStringAsFixed(1)} km',
                            ),
                            _DetailRow(
                              icon: Icons.phone,
                              label: 'Teléfono',
                              value: user.telefono.isNotEmpty ? user.telefono : 'No disponible',
                            ),
                            if (application.estado == JobStatus.completada) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.green.shade200),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.check_circle, color: Colors.green),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Trabajo completado exitosamente',
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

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
        return 'En Proceso';
      case JobStatus.rechazada:
        return 'Rechazada';
      case JobStatus.completada:
        return 'Completada';
    }
  }
}

class _StatusIcon extends StatelessWidget {
  final JobStatus estado;

  const _StatusIcon({required this.estado});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;

    switch (estado) {
      case JobStatus.pendiente:
        icon = Icons.hourglass_empty;
        color = Colors.orange;
        break;
      case JobStatus.aceptada:
        icon = Icons.engineering;
        color = Colors.green;
        break;
      case JobStatus.rechazada:
        icon = Icons.cancel;
        color = Colors.red;
        break;
      case JobStatus.completada:
        icon = Icons.check_circle;
        color = Colors.blue;
        break;
    }

    return CircleAvatar(
      backgroundColor: color.withOpacity(0.2),
      child: Icon(icon, color: color),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
