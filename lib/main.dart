import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'providers/activity_provider.dart';
import 'repositories/activity_repository.dart';
import 'repositories/activity_api.dart';
import 'models/activity.dart';
import 'screens/home_screen.dart';

// The box name for Hive storage
const String activityBoxName = 'activities';

/// Performs necessary initializations (like Hive) before running the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Initialize Hive
  // Find the correct local path for storing the app's files
  final appDocumentDirectory = await getApplicationDocumentsDirectory();
  await Hive.initFlutter(appDocumentDirectory.path);
  
  // 2. Register Hive Adapter (This model must be created next!)
  if (!Hive.isAdapterRegistered(ActivityAdapter().typeId)) {
    Hive.registerAdapter(ActivityAdapter());
  }

  // 3. Open the main activity box
  await Hive.openBox<Activity>(activityBoxName);
  
  // 4. Initialize the REST API client (even if it's a mock)
  final api = ActivityApi();
  
  // 5. Initialize the Repository
  final repository = ActivityRepository(api: api, hiveBoxName: activityBoxName);

  // 6. Initialize the Provider and run the app
  final activityProvider = ActivityProvider(repo: repository);
  await activityProvider.init(); // Load data and start location tracking

  runApp(
    MyApp(activityProvider: activityProvider),
  );
}

class MyApp extends StatelessWidget {
  final ActivityProvider activityProvider;
  
  const MyApp({required this.activityProvider, super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Inject the ActivityProvider instance
        ChangeNotifierProvider.value(value: activityProvider),
      ],
      child: MaterialApp(
        title: 'SmartTracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}