// Modelos de datos para ChambaPE
enum UserType { usuario, trabajador }

enum JobStatus { pendiente, aceptada, rechazada, completada }

enum AvailabilityStatus { disponible, noDisponible, enTrabajo }

/// Usuario que solicita trabajos
class User {
  final String id;
  final String nombre;
  final String email;
  final String telefono;
  final String contrasena;
  final double latitud;
  final double longitud;
  final DateTime fechaRegistro;

  User({
    required this.id,
    required this.nombre,
    required this.email,
    required this.telefono,
    required this.contrasena,
    required this.latitud,
    required this.longitud,
    required this.fechaRegistro,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'nombre': nombre,
    'email': email,
    'telefono': telefono,
    'contrasena': contrasena,
    'latitud': latitud,
    'longitud': longitud,
    'fechaRegistro': fechaRegistro.toIso8601String(),
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    nombre: json['nombre'],
    email: json['email'],
    telefono: json['telefono'],
    contrasena: json['contrasena'],
    latitud: json['latitud'],
    longitud: json['longitud'],
    fechaRegistro: DateTime.parse(json['fechaRegistro']),
  );
}

/// Trabajador que ofrece servicios
class Worker {
  final String id;
  final String nombre;
  final String email;
  final String telefono;
  final String contrasena;
  final String profesion; // 'Carpintería', 'Gasfitería', 'Limpieza', 'Cocina'
  final String dni;
  final String certificadoLaboral; // URL o identificador del certificado
  final bool certificadoAprobado; // true si el certificado fue aprobado
  final double latitud;
  final double longitud;
  final AvailabilityStatus disponibilidad;
  final DateTime fechaRegistro;

  Worker({
    required this.id,
    required this.nombre,
    required this.email,
    required this.telefono,
    required this.contrasena,
    required this.profesion,
    required this.dni,
    required this.certificadoLaboral,
    this.certificadoAprobado = false,
    required this.latitud,
    required this.longitud,
    required this.disponibilidad,
    required this.fechaRegistro,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'nombre': nombre,
    'email': email,
    'telefono': telefono,
    'contrasena': contrasena,
    'profesion': profesion,
    'dni': dni,
    'certificadoLaboral': certificadoLaboral,
    'certificadoAprobado': certificadoAprobado,
    'latitud': latitud,
    'longitud': longitud,
    'disponibilidad': disponibilidad.toString(),
    'fechaRegistro': fechaRegistro.toIso8601String(),
  };

  factory Worker.fromJson(Map<String, dynamic> json) => Worker(
    id: json['id'],
    nombre: json['nombre'],
    email: json['email'],
    telefono: json['telefono'],
    contrasena: json['contrasena'],
    profesion: json['profesion'],
    dni: json['dni'] ?? '',
    certificadoLaboral: json['certificadoLaboral'] ?? '',
    certificadoAprobado: json['certificadoAprobado'] ?? false,
    latitud: json['latitud'],
    longitud: json['longitud'],
    disponibilidad: AvailabilityStatus.values.firstWhere(
      (e) => e.toString() == json['disponibilidad'],
      orElse: () => AvailabilityStatus.noDisponible,
    ),
    fechaRegistro: DateTime.parse(json['fechaRegistro']),
  );

  Worker copyWith({
    String? id,
    String? nombre,
    String? email,
    String? telefono,
    String? contrasena,
    String? profesion,
    String? dni,
    String? certificadoLaboral,
    bool? certificadoAprobado,
    double? latitud,
    double? longitud,
    AvailabilityStatus? disponibilidad,
    DateTime? fechaRegistro,
  }) {
    return Worker(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      contrasena: contrasena ?? this.contrasena,
      profesion: profesion ?? this.profesion,
      dni: dni ?? this.dni,
      certificadoLaboral: certificadoLaboral ?? this.certificadoLaboral,
      certificadoAprobado: certificadoAprobado ?? this.certificadoAprobado,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      disponibilidad: disponibilidad ?? this.disponibilidad,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    );
  }
}

/// Solicitud de trabajo del usuario
class JobRequest {
  final String id;
  final String usuarioId;
  final String titulo;
  final String descripcion;
  final String profesionRequerida;
  final List<String> habilidadesRequeridas;
  final double latitud;
  final double longitud;
  final double radioBusqueda; // en metros
  final DateTime fechaCreacion;
  final JobStatus estado;

  JobRequest({
    required this.id,
    required this.usuarioId,
    required this.titulo,
    required this.descripcion,
    required this.profesionRequerida,
    required this.habilidadesRequeridas,
    required this.latitud,
    required this.longitud,
    required this.radioBusqueda,
    required this.fechaCreacion,
    required this.estado,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'usuarioId': usuarioId,
    'titulo': titulo,
    'descripcion': descripcion,
    'profesionRequerida': profesionRequerida,
    'habilidadesRequeridas': habilidadesRequeridas,
    'latitud': latitud,
    'longitud': longitud,
    'radioBusqueda': radioBusqueda,
    'fechaCreacion': fechaCreacion.toIso8601String(),
    'estado': estado.toString(),
  };

  factory JobRequest.fromJson(Map<String, dynamic> json) => JobRequest(
    id: json['id'],
    usuarioId: json['usuarioId'],
    titulo: json['titulo'],
    descripcion: json['descripcion'],
    profesionRequerida: json['profesionRequerida'],
    habilidadesRequeridas: List<String>.from(json['habilidadesRequeridas']),
    latitud: json['latitud'],
    longitud: json['longitud'],
    radioBusqueda: json['radioBusqueda'],
    fechaCreacion: DateTime.parse(json['fechaCreacion']),
    estado: JobStatus.values.firstWhere(
      (e) => e.toString() == json['estado'],
      orElse: () => JobStatus.pendiente,
    ),
  );
}

/// Solicitud de empleo (aplicación del trabajador)
class JobApplication {
  final String id;
  final String solicitudId;
  final String trabajadorId;
  final DateTime fechaAplicacion;
  final JobStatus estado;
  final double distancia; // en metros

  JobApplication({
    required this.id,
    required this.solicitudId,
    required this.trabajadorId,
    required this.fechaAplicacion,
    required this.estado,
    required this.distancia,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'solicitudId': solicitudId,
    'trabajadorId': trabajadorId,
    'fechaAplicacion': fechaAplicacion.toIso8601String(),
    'estado': estado.toString(),
    'distancia': distancia,
  };

  factory JobApplication.fromJson(Map<String, dynamic> json) => JobApplication(
    id: json['id'],
    solicitudId: json['solicitudId'],
    trabajadorId: json['trabajadorId'],
    fechaAplicacion: DateTime.parse(json['fechaAplicacion']),
    estado: JobStatus.values.firstWhere(
      (e) => e.toString() == json['estado'],
      orElse: () => JobStatus.pendiente,
    ),
    distancia: json['distancia'],
  );
}

/// Chat entre usuario y trabajador
class Chat {
  final String id;
  final String usuarioId;
  final String trabajadorId;
  final String solicitudId;
  final DateTime fechaCreacion;
  final String ultimoMensaje;
  final DateTime ultimoMensajeFecha;

  Chat({
    required this.id,
    required this.usuarioId,
    required this.trabajadorId,
    required this.solicitudId,
    required this.fechaCreacion,
    required this.ultimoMensaje,
    required this.ultimoMensajeFecha,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'usuarioId': usuarioId,
    'trabajadorId': trabajadorId,
    'solicitudId': solicitudId,
    'fechaCreacion': fechaCreacion.toIso8601String(),
    'ultimoMensaje': ultimoMensaje,
    'ultimoMensajeFecha': ultimoMensajeFecha.toIso8601String(),
  };

  factory Chat.fromJson(Map<String, dynamic> json) => Chat(
    id: json['id'],
    usuarioId: json['usuarioId'],
    trabajadorId: json['trabajadorId'],
    solicitudId: json['solicitudId'],
    fechaCreacion: DateTime.parse(json['fechaCreacion']),
    ultimoMensaje: json['ultimoMensaje'],
    ultimoMensajeFecha: DateTime.parse(json['ultimoMensajeFecha']),
  );
}

/// Mensaje individual dentro de un chat
class Message {
  final String id;
  final String chatId;
  final String remitenteId;
  final String contenido;
  final DateTime fecha;
  final bool leido;

  Message({
    required this.id,
    required this.chatId,
    required this.remitenteId,
    required this.contenido,
    required this.fecha,
    this.leido = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'chatId': chatId,
    'remitenteId': remitenteId,
    'contenido': contenido,
    'fecha': fecha.toIso8601String(),
    'leido': leido,
  };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    id: json['id'],
    chatId: json['chatId'],
    remitenteId: json['remitenteId'],
    contenido: json['contenido'],
    fecha: DateTime.parse(json['fecha']),
    leido: json['leido'] ?? false,
  );
}
