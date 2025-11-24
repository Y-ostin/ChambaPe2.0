import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../widgets/common_widgets.dart';

/// Pantalla inicial con opciones de registro/login
class SplashScreen extends StatelessWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.blueAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.work,
                size: 80,
                color: Colors.white,
              ),
              const SizedBox(height: 24),
              const Text(
                'ChambaPE',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Conecta trabajadores con oportunidades',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 64),
              PrimaryButton(
                label: 'Soy Usuario',
                backgroundColor: Colors.white,
                textColor: Colors.blue,
                onPressed: () {
                  Navigator.pushNamed(context, '/user-selection');
                },
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Soy Trabajador',
                backgroundColor: Colors.white,
                textColor: Colors.blue,
                onPressed: () {
                  Navigator.pushNamed(context, '/worker-selection');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Selección de Login/Registro para Usuario
class UserSelectionScreen extends StatelessWidget {
  const UserSelectionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuario'),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PrimaryButton(
              label: 'Registrarse',
              onPressed: () {
                Navigator.pushNamed(context, '/register-user');
              },
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Iniciar Sesión',
              backgroundColor: Colors.green,
              onPressed: () {
                Navigator.pushNamed(context, '/login-user');
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Selección de Login/Registro para Trabajador
class WorkerSelectionScreen extends StatelessWidget {
  const WorkerSelectionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trabajador'),
        backgroundColor: Colors.orange,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PrimaryButton(
              label: 'Registrarse',
              backgroundColor: Colors.orange,
              onPressed: () {
                Navigator.pushNamed(context, '/register-worker');
              },
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Iniciar Sesión',
              backgroundColor: Colors.deepOrange,
              onPressed: () {
                Navigator.pushNamed(context, '/login-worker');
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Registro de Usuario
class RegisterUserScreen extends StatefulWidget {
  const RegisterUserScreen({Key? key}) : super(key: key);

  @override
  State<RegisterUserScreen> createState() => _RegisterUserScreenState();
}

class _RegisterUserScreenState extends State<RegisterUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  Future<void> _register(AuthService authService) async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Simular ubicación (para demo)
      final error = await authService.registerUser(
        nombre: _nombreController.text,
        email: _emailController.text,
        telefono: _telefonoController.text,
        contrasena: _contrasenaController.text,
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
        title: const Text('Registrar Usuario'),
        backgroundColor: Colors.blue,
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
              const SizedBox(height: 20),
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
              const SizedBox(height: 20),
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
              const SizedBox(height: 20),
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
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Registrarse',
                isLoading: _isLoading,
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

/// Login de Usuario
class LoginUserScreen extends StatefulWidget {
  const LoginUserScreen({Key? key}) : super(key: key);

  @override
  State<LoginUserScreen> createState() => _LoginUserScreenState();
}

class _LoginUserScreenState extends State<LoginUserScreen> {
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

    final error = await authService.loginUser(
      email: _emailController.text,
      contrasena: _contrasenaController.text,
    );

    setState(() => _isLoading = false);

    if (error != null) {
      showAlertDialog(context, title: 'Error', message: error);
    } else {
      Navigator.pushReplacementNamed(context, '/user-home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Iniciar Sesión'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 60),
            const Icon(
              Icons.person,
              size: 80,
              color: Colors.blue,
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
