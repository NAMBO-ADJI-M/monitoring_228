import 'dart:developer' as developer;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart'; 
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/search_screen.dart';
import 'screens/media_selection_screen.dart';
import 'screens/monitoring_screen.dart';
import 'screens/report_screen.dart';
import 'screens/profile_screen.dart';
import 'web_dashboard/butodra_login_screen.dart';
import 'web_dashboard/butodra_dashboard.dart';
import 'providers/monitoring_provider.dart';
import 'services/notification_service.dart';
import 'services/auth_service.dart';
import 'services/firebase_service.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = MyHttpOverrides();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseDatabase.instance.setPersistenceEnabled(true);
    FirebaseDatabase.instance.ref().keepSynced(true);
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  } catch (e) {
    developer.log("Erreur Firebase : $e");
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MonitoringProvider()),
      ],
      child: const Monitoring228App(),
    ),
  );
}

class Monitoring228App extends StatelessWidget {
  const Monitoring228App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Monitoring 228',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006B3F), secondary: const Color(0xFFE4222D)),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const RootWrapper(),
        '/butodra': (context) => const ButodraLoginScreen(),
      },
    );
  }
}

class RootWrapper extends StatelessWidget {
  const RootWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final firebaseService = FirebaseService();
    
    return StreamBuilder<User?>(
      stream: AuthService().user,
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (authSnapshot.hasData && authSnapshot.data != null) {
          return StreamBuilder<String>(
            stream: firebaseService.getUserRole(authSnapshot.data!.uid),
            builder: (context, roleSnapshot) {
              // Si on a une erreur ou si on a fini d'attendre (même sans données)
              if (roleSnapshot.hasError) {
                return const HomeScreen(); // Fallback en cas d'erreur de permission
              }
              
              if (roleSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }

              if (roleSnapshot.data == 'admin') {
                return const ButodraDashboard();
              }
              return const HomeScreen();
            },
          );
        }
        return const LoginScreen();
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    NotificationService().initialize(context);
  }

  static const List<Widget> _widgetOptions = <Widget>[
    SearchScreen(),
    MediaSelectionScreen(),
    MonitoringScreen(),
    ReportScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MonitoringProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring 228', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())),
          ),
        ],
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: IndexedStack(
        index: provider.currentTabIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Indexation'),
          BottomNavigationBarItem(icon: Icon(Icons.radio), label: 'Audit'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Tendances'),
          BottomNavigationBarItem(icon: Icon(Icons.description), label: 'Rapports'),
        ],
        currentIndex: provider.currentTabIndex,
        selectedItemColor: const Color(0xFF006B3F),
        onTap: (index) => provider.setTabIndex(index),
      ),
    );
  }
}
