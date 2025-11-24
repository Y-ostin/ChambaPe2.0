import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/auth_service.dart';
import '../../widgets/common_widgets.dart';

/// Registro de Trabajador (Nueva versión con validación de certificado)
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
  final _dniController = TextEditingController();
  
  String? _selectedProfesion;
  String? _certificadoSimulado;
  String? _certificadoFileName;
  PlatformFile? _certificadoFile;
  bool _isLoading = false;

  final List<Map<String, dynamic>> profesiones = [
    {
      'nombre': 'Carpintería',
      'icon': Icons.construction,
      'color': Colors.brown,
    },
    {
      'nombre': 'Gasfitería',
      'icon': Icons.plumbing,
      'color': Colors.blue,
    },
    {
      'nombre': 'Limpieza',
      'icon': Icons.cleaning_services,
      'color': Colors.green,
    },
    {
      'nombre': 'Cocina',
      'icon': Icons.restaurant,
      'color': Colors.orange,
    },
  ];

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _contrasenaController.dispose();
    _dniController.dispose();
    super.dispose();
  }

  Future<void> _simularCargaCertificado() async {
    try {
      // Abrir selector de archivos
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        
        setState(() => _isLoading = true);
        
        // Simular procesamiento del archivo
        await Future.delayed(const Duration(seconds: 1));
        
        // Validar el nombre del archivo para simular análisis
        // En producción, aquí se enviaría el archivo a un servicio de análisis
        // IMPORTANTE: Para testing, validamos solo el NOMBRE del archivo
        // Si el nombre contiene palabras prohibidas, lo rechazamos
        // Esto permite al usuario controlar el resultado del test
        final nombreArchivo = file.name.toUpperCase();
        
        // El contenido se marca como LIMPIO por defecto
        // Solo se marca como problemático si el nombre del archivo lo indica
        final contenido = (nombreArchivo.contains('ANTECEDENTES') ||
                          nombreArchivo.contains('DELITO') ||
                          nombreArchivo.contains('ROBO') ||
                          nombreArchivo.contains('CRIMINAL'))
            ? 'ANTECEDENTES_PENALES_DETECTADOS_${file.name}'
            : 'CERTIFICADO_LIMPIO_${file.name}';
        
        setState(() {
          _certificadoFile = file;
          _certificadoFileName = file.name;
          _certificadoSimulado = contenido;
          _isLoading = false;
        });

        if (mounted) {
          showAlertDialog(
            context,
            title: 'Certificado Cargado',
            message: 'Archivo "${file.name}" cargado exitosamente.\nTamaño: ${(file.size / 1024).toStringAsFixed(2)} KB',
            onPressed: () {},
          );
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        showAlertDialog(
          context,
          title: 'Error',
          message: 'No se pudo cargar el archivo: $e',
          onPressed: () {},
        );
      }
    }
  }

  bool _validarCertificado(String certificado) {
    // Validación simple: si contiene palabras prohibidas, rechaza
    final palabrasProhibidas = [
      'ANTECEDENTES',
      'DELITO',
      'ROBO',
      'VIOLENCIA',
      'FRAUDE',
      'CONDENA',
    ];

    for (var palabra in palabrasProhibidas) {
      if (certificado.toUpperCase().contains(palabra)) {
        return false;
      }
    }

    return true;
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedProfesion == null) {
      showAlertDialog(
        context,
        title: 'Error',
        message: 'Por favor selecciona una profesión.',
        onPressed: () {},
      );
      return;
    }

    if (_certificadoSimulado == null) {
      showAlertDialog(
        context,
        title: 'Error',
        message: 'Por favor carga tu certificado laboral.',
        onPressed: () {},
      );
      return;
    }

    // Validar certificado
    final certificadoValido = _validarCertificado(_certificadoSimulado!);

    if (!certificadoValido) {
      // Redirigir a pantalla de solicitud pendiente
      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          '/worker-pending-approval',
          arguments: {
            'nombre': _nombreController.text,
            'email': _emailController.text,
            'dni': _dniController.text,
          },
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    final authService = Provider.of<AuthService>(context, listen: false);

    final error = await authService.registerWorker(
      nombre: _nombreController.text,
      email: _emailController.text,
      telefono: _telefonoController.text,
      contrasena: _contrasenaController.text,
      profesion: _selectedProfesion!,
      dni: _dniController.text,
      certificadoLaboral: _certificadoSimulado!,
      certificadoAprobado: true,
      latitud: -12.0464 + (DateTime.now().millisecond % 100) * 0.001,
      longitud: -77.0428 + (DateTime.now().millisecond % 100) * 0.001,
    );

    setState(() => _isLoading = false);

    if (error != null) {
      if (mounted) {
        showAlertDialog(
          context,
          title: 'Error',
          message: error,
          onPressed: () {},
        );
      }
    } else {
      if (mounted) {
        showAlertDialog(
          context,
          title: 'Éxito',
          message: 'Registro exitoso. Ahora puedes iniciar sesión.',
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/login-worker');
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Trabajador'),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Información Personal',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Nombre Completo',
                hint: 'Juan Pérez',
                controller: _nombreController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa tu nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Email',
                hint: 'juan@example.com',
                controller: _emailController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa tu email';
                  }
                  if (!value.contains('@')) {
                    return 'Email inválido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Teléfono',
                hint: '987654321',
                controller: _telefonoController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa tu teléfono';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'DNI',
                hint: '12345678',
                controller: _dniController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa tu DNI';
                  }
                  if (value.length != 8) {
                    return 'DNI debe tener 8 dígitos';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Contraseña',
                hint: '******',
                controller: _contrasenaController,
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa tu contraseña';
                  }
                  if (value.length < 6) {
                    return 'Contraseña debe tener al menos 6 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              const Text(
                'Selecciona tu Profesión',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                ),
                itemCount: profesiones.length,
                itemBuilder: (context, index) {
                  final profesion = profesiones[index];
                  final isSelected = _selectedProfesion == profesion['nombre'];

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedProfesion = profesion['nombre'];
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? profesion['color'].withOpacity(0.1)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? profesion['color']
                              : Colors.grey.shade300,
                          width: isSelected ? 3 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: profesion['color'].withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : [],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            profesion['icon'],
                            size: 48,
                            color: isSelected
                                ? profesion['color']
                                : Colors.grey.shade600,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            profesion['nombre'],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? profesion['color']
                                  : Colors.grey.shade800,
                            ),
                          ),
                          if (isSelected)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Icon(
                                Icons.check_circle,
                                color: profesion['color'],
                                size: 24,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),
              const Text(
                'Certificado Laboral',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Sube tu certificado de antecedentes laborales/penales. Será validado automáticamente.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _simularCargaCertificado,
                icon: Icon(
                  _certificadoSimulado != null
                      ? Icons.check_circle
                      : Icons.upload_file,
                ),
                label: Text(
                  _certificadoFileName != null
                      ? 'Archivo: ${_certificadoFileName!.length > 20 ? _certificadoFileName!.substring(0, 20) + "..." : _certificadoFileName}'
                      : 'Cargar Certificado (PDF, JPG, PNG)',
                  textAlign: TextAlign.center,
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  side: BorderSide(
                    color: _certificadoSimulado != null
                        ? Colors.green
                        : Colors.grey,
                    width: 2,
                  ),
                ),
              ),
              if (_certificadoFileName != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green, size: 16),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          _certificadoFileName!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _certificadoFile = null;
                            _certificadoFileName = null;
                            _certificadoSimulado = null;
                          });
                        },
                        child: const Icon(Icons.close, color: Colors.red, size: 16),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Registrar',
                onPressed: () {
                  if (!_isLoading) _register();
                },
                isLoading: _isLoading,
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/login-worker');
                },
                child: const Text('¿Ya tienes cuenta? Inicia sesión'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pantalla de Login para Trabajador
class LoginWorkerScreen extends StatefulWidget {
  const LoginWorkerScreen({Key? key}) : super(key: key);

  @override
  State<LoginWorkerScreen> createState() => _LoginWorkerScreenState();
}

class _LoginWorkerScreenState extends State<LoginWorkerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authService = Provider.of<AuthService>(context, listen: false);

    final error = await authService.loginWorker(
      email: _emailController.text,
      contrasena: _contrasenaController.text,
    );

    setState(() => _isLoading = false);

    if (error != null) {
      if (mounted) {
        showAlertDialog(
          context,
          title: 'Error',
          message: error,
          onPressed: () {},
        );
      }
    } else {
      // Login exitoso - navegar al home del trabajador
      if (mounted) {
        print('✅ Login trabajador exitoso - navegando a /worker-home');
        Navigator.pushReplacementNamed(context, '/worker-home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Trabajador'),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Icon(
                Icons.work,
                size: 80,
                color: Colors.orange,
              ),
              const SizedBox(height: 24),
              const Text(
                'Bienvenido Trabajador',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              CustomTextField(
                label: 'Email',
                hint: 'juan@example.com',
                controller: _emailController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa tu email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Contraseña',
                hint: '******',
                controller: _contrasenaController,
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa tu contraseña';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Iniciar Sesión',
                onPressed: () {
                  if (!_isLoading) _login();
                },
                isLoading: _isLoading,
                backgroundColor: Colors.orange,
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/register-worker');
                },
                child: const Text('¿No tienes cuenta? Regístrate'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
