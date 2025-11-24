import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/common_widgets.dart';

/// Pantalla de ajustes/configuración
class SettingsScreen extends StatefulWidget {
  final bool isWorker;

  const SettingsScreen({
    Key? key,
    this.isWorker = false,
  }) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _locationEnabled = true;
  double _searchRadius = 5.0; // km

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final color = widget.isWorker ? Colors.orange : Colors.blue;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes'),
        backgroundColor: color,
      ),
      body: ListView(
        children: [
          // Sección: Preferencias
          _SectionHeader(title: 'Preferencias'),
          _SwitchTile(
            icon: Icons.notifications,
            title: 'Notificaciones',
            subtitle: 'Recibir notificaciones de nuevos trabajos',
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() {
                _notificationsEnabled = value;
              });
            },
          ),
          _SwitchTile(
            icon: Icons.location_on,
            title: 'Ubicación',
            subtitle: 'Permitir acceso a la ubicación',
            value: _locationEnabled,
            onChanged: (value) {
              setState(() {
                _locationEnabled = value;
              });
            },
          ),

          // Radio de búsqueda
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.radar, color: color),
                    const SizedBox(width: 16),
                    const Text(
                      'Radio de búsqueda',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${_searchRadius.toStringAsFixed(1)} km',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Slider(
                  value: _searchRadius,
                  min: 1.0,
                  max: 50.0,
                  divisions: 49,
                  label: '${_searchRadius.toStringAsFixed(1)} km',
                  activeColor: color,
                  onChanged: (value) {
                    setState(() {
                      _searchRadius = value;
                    });
                  },
                ),
              ],
            ),
          ),

          const Divider(),

          // Sección: Cuenta
          _SectionHeader(title: 'Cuenta'),
          _NavigationTile(
            icon: Icons.person,
            title: 'Editar perfil',
            onTap: () {
              showAlertDialog(
                context,
                title: 'Próximamente',
                message: 'La edición de perfil estará disponible pronto',
              );
            },
          ),
          _NavigationTile(
            icon: Icons.lock,
            title: 'Cambiar contraseña',
            onTap: () {
              showAlertDialog(
                context,
                title: 'Próximamente',
                message: 'El cambio de contraseña estará disponible pronto',
              );
            },
          ),
          _NavigationTile(
            icon: Icons.delete_forever,
            title: 'Eliminar cuenta',
            subtitle: 'Esta acción no se puede deshacer',
            textColor: Colors.red,
            onTap: () {
              _showDeleteAccountDialog(context);
            },
          ),

          const Divider(),

          // Sección: Información
          _SectionHeader(title: 'Información'),
          _NavigationTile(
            icon: Icons.help,
            title: 'Ayuda y soporte',
            onTap: () {
              showAlertDialog(
                context,
                title: 'Ayuda',
                message: 'Para soporte, contacta a: soporte@chambape.com',
              );
            },
          ),
          _NavigationTile(
            icon: Icons.privacy_tip,
            title: 'Política de privacidad',
            onTap: () {
              showAlertDialog(
                context,
                title: 'Política de Privacidad',
                message: 'Próximamente disponible',
              );
            },
          ),
          _NavigationTile(
            icon: Icons.description,
            title: 'Términos y condiciones',
            onTap: () {
              showAlertDialog(
                context,
                title: 'Términos y Condiciones',
                message: 'Próximamente disponible',
              );
            },
          ),
          _NavigationTile(
            icon: Icons.info,
            title: 'Acerca de',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'ChambaPE',
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(Icons.work, size: 48, color: Colors.blue),
                children: [
                  const Text('Plataforma de conexión entre usuarios y trabajadores'),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          // Botón de cerrar sesión
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar Sesión'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: () {
                _showLogoutDialog(context, authService);
              },
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthService authService) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              authService.logout();
              Navigator.pop(dialogContext); // Cerrar diálogo
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/',
                (route) => false,
              );
            },
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Eliminar Cuenta'),
          ],
        ),
        content: const Text(
          '¿Estás seguro? Esta acción eliminará permanentemente tu cuenta y todos tus datos. Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(dialogContext);
              showAlertDialog(
                context,
                title: 'Próximamente',
                message: 'La eliminación de cuenta estará disponible pronto',
              );
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      value: value,
      onChanged: onChanged,
    );
  }
}

class _NavigationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? textColor;
  final VoidCallback onTap;

  const _NavigationTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: textColor),
      title: Text(
        title,
        style: TextStyle(color: textColor),
      ),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
