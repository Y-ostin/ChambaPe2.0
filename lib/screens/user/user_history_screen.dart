import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';

/// Pantalla de historial de trabajos del usuario
class UserHistoryScreen extends StatelessWidget {
  const UserHistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Error')));
    }

    final allRequests = authService.storage.getJobRequests()
        .values
        .where((r) => r.usuarioId == user.id)
        .toList()
      ..sort((a, b) => b.fechaCreacion.compareTo(a.fechaCreacion));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Trabajos'),
        backgroundColor: Colors.blue,
      ),
      body: allRequests.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey),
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
              itemCount: allRequests.length,
              itemBuilder: (context, index) {
                final request = allRequests[index];
                final applications = authService.storage
                    .getApplicationsByJobRequestId(request.id);
                Worker? worker;
                if (applications.isNotEmpty) {
                  final acceptedApp = applications.firstWhere(
                    (app) => app.estado == JobStatus.aceptada,
                    orElse: () => applications.first,
                  );
                  worker = authService.storage.getWorkerById(acceptedApp.trabajadorId);
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ExpansionTile(
                    leading: _StatusIcon(estado: request.estado),
                    title: Text(
                      request.titulo,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(request.fechaCreacion),
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(request.estado).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _getStatusText(request.estado),
                            style: TextStyle(
                              fontSize: 12,
                              color: _getStatusColor(request.estado),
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
                              label: 'Radio',
                              value: '${request.radioBusqueda}m',
                            ),
                            if (worker != null) ...[
                              const Divider(),
                              _DetailRow(
                                icon: Icons.person,
                                label: 'Trabajador',
                                value: worker.nombre,
                              ),
                              _DetailRow(
                                icon: Icons.phone,
                                label: 'Teléfono',
                                value: worker.telefono,
                              ),
                            ],
                            if (request.estado == JobStatus.completada) ...[
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.star),
                                  label: const Text('Valorar Trabajador'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber,
                                  ),
                                  onPressed: () {
                                    // TODO: Implementar valoración
                                  },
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
