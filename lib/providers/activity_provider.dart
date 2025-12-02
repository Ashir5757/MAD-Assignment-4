import 'dart:io'; // <--- NEW: Required for platform checks
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../models/activity.dart';
import '../repositories/activity_repository.dart';

/// Manages the state for activities, location tracking, and data synchronization.
class ActivityProvider extends ChangeNotifier {
  final ActivityRepository repo;
  
  // State variables for data and UI
  List<Activity> activities = [];
  bool loading = false;
  List<Activity> recentOffline = [];

  // GPS Tracking State
  Position? _currentLocation;
  StreamSubscription<Position>? _positionStreamSubscription;

  // Getter for the current location to be used by UI components (e.g., HomeScreen)
  Position? get currentLocation => _currentLocation;

  ActivityProvider({required this.repo});

  /// Initializes the provider by loading saved activities and starting location tracking.
  @override
  Future<void> init() async {
    loading = true;
    notifyListeners();
    
    // 1. Load saved activities
    activities = await repo.getAll();
    recentOffline = activities.take(5).toList();
    
    // 2. Start continuous location tracking
    await _initLocationTracking();

    loading = false;
    notifyListeners();
  }
  
  /// Sets up location service checks and starts the GPS position stream.
  Future<void> _initLocationTracking() async {
    // FIX: Conditionally skip location code on platforms known to be unsupported (like Linux).
    // This allows the app to run without crashing on desktop.
    if (Platform.isLinux || Platform.isWindows) {
      debugPrint('Skipping location tracking: Unsupported desktop platform.');
      return;
    }

    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('Location services are disabled.');
      return;
    }

    // Check permissions
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        debugPrint('Location permissions are denied.');
        return;
      }
    }

    // Permissions are granted, start the position stream
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Update every 10 meters
    );

    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
      (Position position) {
        _currentLocation = position;
        // Notify listeners so the HomeScreen map can update the location marker
        notifyListeners();
        debugPrint('New location: ${_currentLocation?.latitude}, ${_currentLocation?.longitude}');
      },
      onError: (error) {
        debugPrint('Location stream error: $error');
      },
      cancelOnError: true,
    );
    
    // Get the initial location immediately
    try {
      _currentLocation = await Geolocator.getCurrentPosition();
    } catch (e) {
      debugPrint('Could not get initial location: $e');
    }
  }

  /// Logs a new activity using the current GPS location.
  Future<void> addActivity({File? image}) async {
    if (_currentLocation == null) {
      // Allow saving activity with a dummy location if GPS is skipped (e.g., on Linux)
      if (Platform.isLinux || Platform.isWindows) {
        debugPrint('Using default location for desktop testing.');
        _currentLocation = Position(
          latitude: 0.0, 
          longitude: 0.0, 
          timestamp: DateTime.now(), 
          accuracy: 0.0, 
          altitude: 0.0, 
          altitudeAccuracy: 0.0, 
          heading: 0.0, 
          headingAccuracy: 0.0, 
          speed: 0.0, 
          speedAccuracy: 0.0
        );
      } else {
        debugPrint('Cannot log activity: GPS location not yet available.');
        return;
      }
    }

    loading = true;
    notifyListeners();

    final id = const Uuid().v4();
    final activity = Activity(
      id: id,
      // Use the live, tracked location from the provider state
      latitude: _currentLocation!.latitude,
      longitude: _currentLocation!.longitude,
      timestamp: DateTime.now(),
      imagePath: image?.path,
    );
    
    try {
      // Attempt to sync to remote API
      final created = await repo.create(activity, image: image);
      activities.insert(0, created);
    } catch (e) {
      activities.insert(0, activity);
      debugPrint('Activity saved locally (Offline). Error during sync: $e');
    }
    
    recentOffline = activities.take(5).toList();
    loading = false;
    notifyListeners();
  }

  Future<void> deleteActivity(String id) async {
    loading = true; 
    notifyListeners();
    await repo.delete(id);
    activities.removeWhere((a) => a.id == id);
    recentOffline = activities.take(5).toList();
    loading = false; 
    notifyListeners();
  }

  Future<List<Activity>> search(String q) => repo.search(q);
  
  /// Cleans up resources when the provider is no longer needed.
  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }
}