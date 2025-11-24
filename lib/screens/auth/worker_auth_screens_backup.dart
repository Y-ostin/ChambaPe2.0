import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../widgets/common_widgets.dart';

/// Registro de Trabajador
class RegisterWorkerScreen extends StatefulWidget {
  const RegisterWorkerScreen({Key? key}) : super(key: key);

  @override
  State<RegisterWorkerScreen> createState() => _RegisterWorkerScreenState();
}

class _RegisterWorkerScreenState extends State<RegisterWorkerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _profesionController = TextEditingController();
  final _experienciaController = TextEditingController();
  final _habilidadesController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _contrasenaController.dispose();
    _profesionController.dispose();
    _experienciaController.dispose();
    _habilidadesController.dispose();
    super.dispose();
  }

  Future<void> _register(AuthService authService) async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final habilidades = _habilidadesController.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      // Simular ubicación (para demo)
      final error = await authService.registerWorker(
        nombre: _nombreController.text,
        email: _emailController.text,
        telefono: _telefonoController.text,
        contrasena: _contrasenaController.text,
        profesion: _profesionController.text,
        dni: '12345678', // DNI temporal para demo
        certificadoLaboral: 'No proporcionado', // Certificado temporal
        certificadoAprobado: false, // Pendiente de aprobación
        latitud: -12.0462 + (DateTime.now().millisecond % 100) * 0.0001,
        longitud: -77.0369 + (DateTime.now().millisecond % 100) * 0.0001,
      );

      setState(() => _isLoading = false);

      if (error != null) {
        showAlertDialog(context, title: 'Error', message: error);
      } else {
        showAlertDialog(
          context,
          title: 'Éxito',
          message: 'Registro completado. Inicia sesión.',
          onPressed: () => Navigator.pop(context),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Trabajador'),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                label: 'Nombre Completo',
                hint: 'Tu nombre',
                controller: _nombreController,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Campo requerido';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Email',
                hint: 'tu@email.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Campo requerido';
                  if (!value!.contains('@')) return 'Email inválido';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Teléfono',
                hint: '+51987654321',
                controller: _telefonoController,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Campo requerido';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Contraseña',
                hint: 'Mínimo 6 caracteres',
                controller: _contrasenaController,
                obscureText: true,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Campo requerido';
                  if (value!.length < 6) return 'Mínimo 6 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Profesión',
                hint: 'Ej: Plomero, Electricista, etc.',
                controller: _profesionController,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Campo requerido';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Años de Experiencia',
                hint: 'Ej: 5 años',
                controller: _experienciaController,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Campo requerido';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Habilidades (separadas por coma)',
                hint: 'Ej: reparación, instalación, mantenimiento',
                controller: _habilidadesController,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Campo requerido';
                  return null;
                },
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Registrarse',
                isLoading: _isLoading,
                backgroundColor: Colors.orange,
                onPressed: () => _register(
                  Provider.of<AuthService>(context, listen: false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Login de Trabajador
class LoginWorkerScreen extends StatefulWidget {
  const LoginWorkerScreen({Key? key}) : super(key: key);

  @override
  State<LoginWorkerScreen> createState() => _LoginWorkerScreenState();
}

class _LoginWorkerScreenState extends State<LoginWorkerScreen> {
  final _emailController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  Future<void> _login(AuthService authService) async {
    if (_emailController.text.isEmpty || _contrasenaController.text.isEmpty) {
      showAlertDialog(context, title: 'Error', message: 'Completa todos los campos');
      return;
    }

    setState(() => _isLoading = true);

    final error = await authService.loginWorker(
      email: _emailController.text,
      contrasena: _contrasenaController.text,
    );

    setState(() => _isLoading = false);

    if (error != null) {
      showAlertDialog(context, title: 'Error', message: error);
    } else {
      Navigator.pushReplacementNamed(context, '/worker-home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Iniciar Sesión'),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 60),
            const Icon(
              Icons.build,
              size: 80,
              color: Colors.orange,
            ),
            const SizedBox(height: 40),
            CustomTextField(
              label: 'Email',
              hint: 'tu@email.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 20),
            CustomTextField(
              label: 'Contraseña',
              hint: 'Tu contraseña',
              controller: _contrasenaController,
              obscureText: true,
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: 'Iniciar Sesión',
              isLoading: _isLoading,
              backgroundColor: Colors.orange,
              onPressed: () => _login(
                Provider.of<AuthService>(context, listen: false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
