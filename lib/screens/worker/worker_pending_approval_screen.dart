import 'package:flutter/material.dart';

/// Pantalla que se muestra cuando el certificado laboral es rechazado
class WorkerPendingApprovalScreen extends StatelessWidget {
  const WorkerPendingApprovalScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final nombre = args?['nombre'] ?? 'Usuario';
    final email = args?['email'] ?? '';
    final dni = args?['dni'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Solicitud Pendiente'),
        backgroundColor: Colors.red.shade700,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Icon(
              Icons.pending_actions,
              size: 100,
              color: Colors.red.shade700,
            ),
            const SizedBox(height: 24),
            const Text(
              'Certificado Rechazado',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Lo sentimos, tu certificado laboral no ha pasado la validación automática.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.warning_amber, color: Colors.red),
                      SizedBox(width: 8),
                      Text(
                        'Motivos Posibles',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('• Antecedentes penales detectados'),
                  const Text('• Certificado con irregularidades'),
                  const Text('• Información inconsistente'),
                  const Text('• Delitos graves registrados'),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(
                        'Tu Información',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Nombre: $nombre'),
                  Text('Email: $email'),
                  Text('DNI: $dni'),
                  const SizedBox(height: 12),
                  const Text(
                    'Esta información ha sido enviada al administrador para revisión manual.',
                    style: TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Próximos Pasos',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.phone, color: Colors.green),
                title: const Text('Contacta al Administrador'),
                subtitle: const Text('+51 987 654 321'),
                onTap: () {
                  // Aquí podrías abrir el marcador telefónico
                },
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.email, color: Colors.blue),
                title: const Text('Envía un Correo'),
                subtitle: const Text('admin@chambape.com'),
                onTap: () {
                  // Aquí podrías abrir el cliente de email
                },
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.chat, color: Colors.orange),
                title: const Text('WhatsApp Soporte'),
                subtitle: const Text('Mensaje directo'),
                onTap: () {
                  // Aquí podrías abrir WhatsApp
                },
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/worker-selection',
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: const Text('Volver al Inicio'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Recibirás una notificación cuando tu solicitud sea revisada.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
