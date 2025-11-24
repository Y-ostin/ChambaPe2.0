import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import 'chat_screen.dart';

/// Pantalla que muestra todas las conversaciones activas
class ChatListScreen extends StatelessWidget {
  final bool isWorker;

  const ChatListScreen({Key? key, required this.isWorker}) : super(key: key);

  String _formatTime(DateTime fecha) {
    final now = DateTime.now();
    final difference = now.difference(fecha);

    if (difference.inDays == 0) {
      final hour = fecha.hour.toString().padLeft(2, '0');
      final minute = fecha.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    } else if (difference.inDays == 1) {
      return 'Ayer';
    } else if (difference.inDays < 7) {
      final days = ['Dom', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb'];
      return days[fecha.weekday % 7];
    } else {
      final day = fecha.day.toString().padLeft(2, '0');
      final month = fecha.month.toString().padLeft(2, '0');
      return '$day/$month';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final currentUserId = isWorker
        ? authService.currentWorker?.id
        : authService.currentUser?.id;

    if (currentUserId == null) {
      return const Scaffold(
        body: Center(child: Text('Error: Usuario no encontrado')),
      );
    }

    final chats = authService.getChatsByUserId(currentUserId, isWorker);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mensajes'),
        backgroundColor: isWorker ? Colors.orange : Colors.blue,
      ),
      body: chats.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 80,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No tienes conversaciones',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isWorker
                        ? 'Acepta trabajos para chatear con clientes'
                        : 'Contrata trabajadores para iniciar conversaciones',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: chats.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final chat = chats[index];
                
                // Obtener información del otro usuario
                final otherUserId = isWorker ? chat.usuarioId : chat.trabajadorId;
                final otherUser = isWorker
                    ? authService.storage.getUserById(otherUserId)
                    : authService.storage.getWorkerById(otherUserId);
                
                if (otherUser == null) {
                  return const SizedBox.shrink();
                }

                final otherUserName = isWorker
                    ? (otherUser as User).nombre
                    : (otherUser as Worker).nombre;

                // Contar mensajes no leídos
                final unreadCount = authService
                    .getMessagesByChatId(chat.id)
                    .where((m) => m.remitenteId != currentUserId && !m.leido)
                    .length;

                return ListTile(
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundColor: isWorker
                        ? Colors.orange.shade100
                        : Colors.blue.shade100,
                    child: Text(
                      otherUserName[0].toUpperCase(),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isWorker ? Colors.orange : Colors.blue,
                      ),
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          otherUserName,
                          style: TextStyle(
                            fontWeight: unreadCount > 0
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        _formatTime(chat.ultimoMensajeFecha),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Row(
                    children: [
                      Expanded(
                        child: Text(
                          chat.ultimoMensaje,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: unreadCount > 0
                                ? Colors.black87
                                : Colors.grey.shade600,
                            fontWeight: unreadCount > 0
                                ? FontWeight.w500
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (unreadCount > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isWorker ? Colors.orange : Colors.blue,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            unreadCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          chatId: chat.id,
                          otherUserName: otherUserName,
                          isWorker: isWorker,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
