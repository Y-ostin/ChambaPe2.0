import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'screens/auth/auth_screens.dart';
import 'screens/auth/worker_auth_screens.dart';
import 'screens/user/user_home_screen.dart';
import 'screens/user/user_profile_screen.dart';
import 'screens/user/user_history_screen.dart';
import 'screens/user/search_worker_screen.dart';
import 'screens/worker/worker_home_screen.dart';
import 'screens/worker/worker_profile_screen.dart';
import 'screens/worker/worker_jobs_history_screen.dart';
import 'screens/worker/worker_pending_approval_screen.dart';
import 'screens/common/settings_screen.dart';
import 'screens/chat/chat_screen.dart';
import 'screens/chat/chat_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final storageService = StorageService();
  await storageService.init();
  
  runApp(ChambaPEApp(storageService: storageService));
}

class ChambaPEApp extends StatelessWidget {
  final StorageService storageService;

  const ChambaPEApp({required this.storageService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<StorageService>(create: (_) => storageService),
        ChangeNotifierProvider(
          create: (_) => AuthService(storageService)..init(),
        ),
      ],
      child: MaterialApp(
        title: 'ChambaPE',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          fontFamily: 'Poppins',
        ),
        home: const _AppRouter(),
        routes: {
          '/user-selection': (context) => const UserSelectionScreen(),
          '/register-user': (context) => const RegisterUserScreen(),
          '/login-user': (context) => const LoginUserScreen(),
          '/user-home': (context) => const UserHomeScreen(),
          '/user-profile': (context) => const UserProfileScreen(),
          '/user-history': (context) => const UserHistoryScreen(),
          '/search-worker': (context) => const SearchWorkerScreen(),
          '/create-job': (context) => const CreateJobScreen(),
          '/worker-selection': (context) => const WorkerSelectionScreen(),
          '/register-worker': (context) => const RegisterWorkerScreen(),
          '/login-worker': (context) => const LoginWorkerScreen(),
          '/worker-home': (context) => const WorkerHomeScreen(),
          '/worker-profile': (context) => const WorkerProfileScreen(),
          '/worker-jobs-history': (context) => const WorkerJobsHistoryScreen(),
          '/worker-availability': (context) => const WorkerAvailabilityScreen(),
          '/worker-pending-approval': (context) => const WorkerPendingApprovalScreen(),
          '/chat': (context) {
            final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
            return ChatScreen(
              chatId: args['chatId'],
              otherUserName: args['otherUserName'],
              isWorker: args['isWorker'],
            );
          },
          '/chat-list': (context) {
            final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
            return ChatListScreen(
              isWorker: args?['isWorker'] ?? false,
            );
          },
          '/settings': (context) {
            final authService = Provider.of<AuthService>(context, listen: false);
            return SettingsScreen(isWorker: authService.currentWorker != null);
          },
        },
      ),
    );
  }
}

/// Router para diriger a la pantalla correcta según el estado de autenticación
class _AppRouter extends StatelessWidget {
  const _AppRouter();

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, _) {
        // Usuario autenticado como usuario
        if (authService.isUserLoggedIn) {
          return const UserHomeScreen();
        }

        // Usuario autenticado como trabajador
        if (authService.isWorkerLoggedIn) {
          return const WorkerHomeScreen();
        }

        // Sin autenticar - mostrar splash screen
        return const SplashScreen();
      },
    );
  }
}
