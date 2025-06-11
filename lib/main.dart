import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forma_training/app_config.dart';
import 'package:forma_training/attachments/queue.dart';
import 'package:forma_training/models/schema.dart';
import 'package:forma_training/core/services/logger_service.dart';
import 'package:forma_training/features/auth/presentation/pages/auth_page.dart';
import 'package:forma_training/features/auth/presentation/providers/auth_providers.dart';

import './powersync.dart';
import './widgets/lists_page.dart';
import './widgets/query_widget.dart';
import './widgets/status_app_bar.dart';

void main() async {
  Logger.root.level = Level.INFO;
  Logger.root.onRecord.listen((record) {
    if (kDebugMode) {
      print(
          '[${record.loggerName}] ${record.level.name}: ${record.time}: ${record.message}');

      if (record.error != null) {
        print(record.error);
      }
      if (record.stackTrace != null) {
        print(record.stackTrace);
      }
    }
  });

  LoggerService.info('main: Application starting up');
  
  WidgetsFlutterBinding
      .ensureInitialized(); //required to get sqlite filepath from path_provider before UI has initialized
  
  LoggerService.info('main: Opening database');
  await openDatabase();

  if (AppConfig.supabaseStorageBucket.isNotEmpty) {
    LoggerService.info('main: Initializing attachment queue');
    initializeAttachmentQueue(db);
  }

  LoggerService.info('main: Starting app with ProviderScope');
  runApp(const ProviderScope(child: MyApp()));
}

const defaultQuery = 'SELECT * from $todosTable';

const sqlConsolePage = Scaffold(
    appBar: StatusAppBar(title: Text('SQL Console')),
    body: QueryWidget(defaultQuery: defaultQuery));

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated = ref.watch(isAuthenticatedProvider);
    
    LoggerService.info('MyApp: Building app, authenticated: $isAuthenticated');
    
    return MaterialApp(
      title: 'Forma Training',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: isAuthenticated ? const ListsPage() : const AuthPage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage(
      {super.key,
      required this.title,
      required this.content,
      this.floatingActionButton});

  final String title;
  final Widget content;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: StatusAppBar(title: Text(title)),
      body: Center(child: content),
      floatingActionButton: floatingActionButton,
      drawer: Drawer(
        // Add a ListView to the drawer. This ensures the user can scroll
        // through the options in the drawer if there isn't enough vertical
        // space to fit everything.
        child: ListView(
          // Important: Remove any padding from the ListView.
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
              child: Text(''),
            ),
            ListTile(
              title: const Text('SQL Console'),
              onTap: () {
                var navigator = Navigator.of(context);
                navigator.pop();

                navigator.push(MaterialPageRoute(
                  builder: (context) => sqlConsolePage,
                ));
              },
            ),
            ListTile(
              title: const Text('Sign Out'),
              onTap: () async {
                var navigator = Navigator.of(context);
                navigator.pop();
                await logout();

                navigator.pushReplacement(MaterialPageRoute(
                  builder: (context) => const AuthPage(),
                ));
              },
            ),
          ],
        ),
      ),
    );
  }
}
