import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:math';
import '../models/models.dart';

/// Servicio de almacenamiento local
class StorageService {
  static const String _usersKey = 'users';
  static const String _workersKey = 'workers';
  static const String _jobRequestsKey = 'job_requests';
  static const String _jobApplicationsKey = 'job_applications';
  static const String _chatsKey = 'chats';
  static const String _messagesKey = 'messages';
  static const String _currentUserKey = 'current_user';
  static const String _currentWorkerKey = 'current_worker';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ==================== USUARIOS ====================

  Future<void> saveUser(User user) async {
    final users = getUsers();
    users[user.id] = user;
    await _prefs.setString(_usersKey, jsonEncode(
      users.map((k, v) => MapEntry(k, v.toJson()))
    ));
  }

  Map<String, User> getUsers() {
    final json = _prefs.getString(_usersKey) ?? '{}';
    final Map<String, dynamic> decoded = jsonDecode(json);
    return decoded.map((k, v) => MapEntry(k, User.fromJson(v)));
  }

  User? getUserById(String id) {
    final users = getUsers();
    return users[id];
  }

  User? getUserByEmail(String email) {
    final users = getUsers();
    for (var user in users.values) {
      if (user.email == email) return user;
    }
    return null;
  }

  Future<void> setCurrentUser(User? user) async {
    if (user == null) {
      await _prefs.remove(_currentUserKey);
    } else {
      await _prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
    }
  }

  User? getCurrentUser() {
    final json = _prefs.getString(_currentUserKey);
    if (json == null) return null;
    return User.fromJson(jsonDecode(json));
  }

  // ==================== TRABAJADORES ====================

  Future<void> saveWorker(Worker worker) async {
    final workers = getWorkers();
    workers[worker.id] = worker;
    await _prefs.setString(_workersKey, jsonEncode(
      workers.map((k, v) => MapEntry(k, v.toJson()))
    ));
  }

  Map<String, Worker> getWorkers() {
    final json = _prefs.getString(_workersKey) ?? '{}';
    final Map<String, dynamic> decoded = jsonDecode(json);
    return decoded.map((k, v) => MapEntry(k, Worker.fromJson(v)));
  }

  Worker? getWorkerById(String id) {
    final workers = getWorkers();
    return workers[id];
  }

  Worker? getWorkerByEmail(String email) {
    final workers = getWorkers();
    for (var worker in workers.values) {
      if (worker.email == email) return worker;
    }
    return null;
  }

  Future<void> setCurrentWorker(Worker? worker) async {
    if (worker == null) {
      await _prefs.remove(_currentWorkerKey);
    } else {
      await _prefs.setString(_currentWorkerKey, jsonEncode(worker.toJson()));
    }
  }

  Worker? getCurrentWorker() {
    final json = _prefs.getString(_currentWorkerKey);
    if (json == null) return null;
    return Worker.fromJson(jsonDecode(json));
  }

  Future<void> updateWorkerAvailability(String workerId, AvailabilityStatus status) async {
    final worker = getWorkerById(workerId);
    if (worker != null) {
      final updatedWorker = worker.copyWith(disponibilidad: status);
      await saveWorker(updatedWorker);
      final currentWorker = getCurrentWorker();
      if (currentWorker?.id == workerId) {
        await setCurrentWorker(updatedWorker);
      }
    }
  }

  // ==================== SOLICITUDES DE TRABAJO ====================

  Future<void> saveJobRequest(JobRequest request) async {
    final requests = getJobRequests();
    requests[request.id] = request;
    await _prefs.setString(_jobRequestsKey, jsonEncode(
      requests.map((k, v) => MapEntry(k, v.toJson()))
    ));
  }

  Map<String, JobRequest> getJobRequests() {
    final json = _prefs.getString(_jobRequestsKey) ?? '{}';
    final Map<String, dynamic> decoded = jsonDecode(json);
    return decoded.map((k, v) => MapEntry(k, JobRequest.fromJson(v)));
  }

  JobRequest? getJobRequestById(String id) {
    final requests = getJobRequests();
    return requests[id];
  }

  List<JobRequest> getJobRequestsByUserId(String userId) {
    final requests = getJobRequests();
    return requests.values.where((r) => r.usuarioId == userId).toList();
  }

  // ==================== APLICACIONES DE TRABAJO ====================

  Future<void> saveJobApplication(JobApplication application) async {
    final applications = getJobApplications();
    applications[application.id] = application;
    await _prefs.setString(_jobApplicationsKey, jsonEncode(
      applications.map((k, v) => MapEntry(k, v.toJson()))
    ));
  }

  Map<String, JobApplication> getJobApplications() {
    final json = _prefs.getString(_jobApplicationsKey) ?? '{}';
    final Map<String, dynamic> decoded = jsonDecode(json);
    return decoded.map((k, v) => MapEntry(k, JobApplication.fromJson(v)));
  }

  List<JobApplication> getApplicationsByWorkerId(String workerId) {
    final applications = getJobApplications();
    return applications.values.where((a) => a.trabajadorId == workerId).toList();
  }

  List<JobApplication> getApplicationsByJobRequestId(String requestId) {
    final applications = getJobApplications();
    return applications.values.where((a) => a.solicitudId == requestId).toList();
  }

  // ==================== CHATS ====================

  Future<void> saveChat(Chat chat) async {
    final chats = getChats();
    chats[chat.id] = chat;
    await _prefs.setString(_chatsKey, jsonEncode(
      chats.map((k, v) => MapEntry(k, v.toJson()))
    ));
  }

  Map<String, Chat> getChats() {
    final json = _prefs.getString(_chatsKey) ?? '{}';
    final Map<String, dynamic> decoded = jsonDecode(json);
    return decoded.map((k, v) => MapEntry(k, Chat.fromJson(v)));
  }

  Chat? getChatById(String id) {
    final chats = getChats();
    return chats[id];
  }

  Chat? getChatBySolicitudId(String solicitudId) {
    final chats = getChats();
    for (var chat in chats.values) {
      if (chat.solicitudId == solicitudId) return chat;
    }
    return null;
  }

  List<Chat> getChatsByUserId(String userId, bool isWorker) {
    final chats = getChats().values.toList();
    if (isWorker) {
      return chats.where((c) => c.trabajadorId == userId).toList()
        ..sort((a, b) => b.ultimoMensajeFecha.compareTo(a.ultimoMensajeFecha));
    } else {
      return chats.where((c) => c.usuarioId == userId).toList()
        ..sort((a, b) => b.ultimoMensajeFecha.compareTo(a.ultimoMensajeFecha));
    }
  }

  // ==================== MENSAJES ====================

  Future<void> saveMessage(Message message) async {
    final messages = getMessages();
    messages[message.id] = message;
    await _prefs.setString(_messagesKey, jsonEncode(
      messages.map((k, v) => MapEntry(k, v.toJson()))
    ));
  }

  Map<String, Message> getMessages() {
    final json = _prefs.getString(_messagesKey) ?? '{}';
    final Map<String, dynamic> decoded = jsonDecode(json);
    return decoded.map((k, v) => MapEntry(k, Message.fromJson(v)));
  }

  List<Message> getMessagesByChatId(String chatId) {
    final messages = getMessages().values.toList();
    return messages.where((m) => m.chatId == chatId).toList()
      ..sort((a, b) => a.fecha.compareTo(b.fecha));
  }

  // ==================== CLEAR DATA (DEBUG) ====================

  Future<void> clearAllData() async {
    await _prefs.remove(_usersKey);
    await _prefs.remove(_workersKey);
    await _prefs.remove(_jobRequestsKey);
    await _prefs.remove(_jobApplicationsKey);
    await _prefs.remove(_currentUserKey);
    await _prefs.remove(_currentWorkerKey);
  }
}

/// Servicio de autenticación
class AuthService with ChangeNotifier {
  final StorageService storage;
  
  User? _currentUser;
  Worker? _currentWorker;
  
  bool _isUserLoggedIn = false;
  bool _isWorkerLoggedIn = false;

  AuthService(this.storage);

  bool get isUserLoggedIn => _isUserLoggedIn;
  bool get isWorkerLoggedIn => _isWorkerLoggedIn;
  bool get isLoggedIn => _isUserLoggedIn || _isWorkerLoggedIn;
  
  User? get currentUser => _currentUser;
  Worker? get currentWorker => _currentWorker;

  Future<void> init() async {
    _currentUser = storage.getCurrentUser();
    _currentWorker = storage.getCurrentWorker();
    _isUserLoggedIn = _currentUser != null;
    _isWorkerLoggedIn = _currentWorker != null;
    notifyListeners();
  }

  // ==================== REGISTRO DE USUARIO ====================

  Future<String?> registerUser({
    required String nombre,
    required String email,
    required String telefono,
    required String contrasena,
    required double latitud,
    required double longitud,
  }) async {
    // Validar email único
    if (storage.getUserByEmail(email) != null) {
      return 'El email ya está registrado';
    }

    final user = User(
      id: _generateId(),
      nombre: nombre,
      email: email,
      telefono: telefono,
      contrasena: contrasena,
      latitud: latitud,
      longitud: longitud,
      fechaRegistro: DateTime.now(),
    );

    await storage.saveUser(user);
    return null; // Sin error
  }

  // ==================== LOGIN DE USUARIO ====================

  Future<String?> loginUser({
    required String email,
    required String contrasena,
  }) async {
    final user = storage.getUserByEmail(email);
    
    if (user == null) {
      return 'Usuario no encontrado';
    }

    if (user.contrasena != contrasena) {
      return 'Contraseña incorrecta';
    }

    _currentUser = user;
    _isUserLoggedIn = true;
    _isWorkerLoggedIn = false;
    _currentWorker = null;
    
    await storage.setCurrentUser(user);
    await storage.setCurrentWorker(null);
    
    notifyListeners();
    return null; // Sin error
  }

  // ==================== REGISTRO DE TRABAJADOR ====================

  Future<String?> registerWorker({
    required String nombre,
    required String email,
    required String telefono,
    required String contrasena,
    required String profesion,
    required String dni,
    required String certificadoLaboral,
    required bool certificadoAprobado,
    required double latitud,
    required double longitud,
  }) async {
    // Validar email único
    if (storage.getWorkerByEmail(email) != null) {
      return 'El email ya está registrado';
    }

    final worker = Worker(
      id: _generateId(),
      nombre: nombre,
      email: email,
      telefono: telefono,
      contrasena: contrasena,
      profesion: profesion,
      dni: dni,
      certificadoLaboral: certificadoLaboral,
      certificadoAprobado: certificadoAprobado,
      latitud: latitud,
      longitud: longitud,
      disponibilidad: AvailabilityStatus.noDisponible,
      fechaRegistro: DateTime.now(),
    );

    await storage.saveWorker(worker);
    return null; // Sin error
  }

  // ==================== LOGIN DE TRABAJADOR ====================

  Future<String?> loginWorker({
    required String email,
    required String contrasena,
  }) async {
    final worker = storage.getWorkerByEmail(email);
    
    if (worker == null) {
      return 'Trabajador no encontrado';
    }

    if (worker.contrasena != contrasena) {
      return 'Contraseña incorrecta';
    }

    _currentWorker = worker;
    _isWorkerLoggedIn = true;
    _isUserLoggedIn = false;
    _currentUser = null;
    
    await storage.setCurrentWorker(worker);
    await storage.setCurrentUser(null);
    
    notifyListeners();
    return null; // Sin error
  }

  // ==================== LOGOUT ====================

  Future<void> logout() async {
    _currentUser = null;
    _currentWorker = null;
    _isUserLoggedIn = false;
    _isWorkerLoggedIn = false;
    
    await storage.setCurrentUser(null);
    await storage.setCurrentWorker(null);
    
    notifyListeners();
  }

  // ==================== ACTUALIZAR DISPONIBILIDAD ====================

  Future<void> updateWorkerAvailability(AvailabilityStatus status) async {
    if (_currentWorker != null) {
      await storage.updateWorkerAvailability(_currentWorker!.id, status);
      // Recargar el worker actualizado
      _currentWorker = storage.getCurrentWorker();
      notifyListeners();
    }
  }

  // ==================== CHAT ====================

  /// Crear o obtener chat existente para una solicitud
  Future<Chat> getOrCreateChat({
    required String usuarioId,
    required String trabajadorId,
    required String solicitudId,
  }) async {
    // Verificar si ya existe un chat para esta solicitud
    final existingChat = storage.getChatBySolicitudId(solicitudId);
    if (existingChat != null) {
      return existingChat;
    }

    // Crear nuevo chat
    final chat = Chat(
      id: _generateId(),
      usuarioId: usuarioId,
      trabajadorId: trabajadorId,
      solicitudId: solicitudId,
      fechaCreacion: DateTime.now(),
      ultimoMensaje: 'Conversación iniciada',
      ultimoMensajeFecha: DateTime.now(),
    );

    await storage.saveChat(chat);
    notifyListeners();
    return chat;
  }

  /// Enviar mensaje en un chat
  Future<void> sendMessage({
    required String chatId,
    required String remitenteId,
    required String contenido,
  }) async {
    final message = Message(
      id: _generateId(),
      chatId: chatId,
      remitenteId: remitenteId,
      contenido: contenido,
      fecha: DateTime.now(),
      leido: false,
    );

    await storage.saveMessage(message);

    // Actualizar último mensaje del chat
    final chat = storage.getChatById(chatId);
    if (chat != null) {
      final updatedChat = Chat(
        id: chat.id,
        usuarioId: chat.usuarioId,
        trabajadorId: chat.trabajadorId,
        solicitudId: chat.solicitudId,
        fechaCreacion: chat.fechaCreacion,
        ultimoMensaje: contenido.length > 50 
            ? '${contenido.substring(0, 50)}...' 
            : contenido,
        ultimoMensajeFecha: DateTime.now(),
      );
      await storage.saveChat(updatedChat);
    }

    notifyListeners();
  }

  /// Obtener chats de un usuario
  List<Chat> getChatsByUserId(String userId, bool isWorker) {
    return storage.getChatsByUserId(userId, isWorker);
  }

  /// Obtener mensajes de un chat
  List<Message> getMessagesByChatId(String chatId) {
    return storage.getMessagesByChatId(chatId);
  }

  String _generateId() {
    return '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(10000)}';
  }
}
