import 'dart:io';
import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

import '../models/activity.dart';

/// A class to simulate all remote API interactions for Activity data.
/// 
/// In a real application, this would handle actual HTTP calls (GET, POST, DELETE)
/// to a RESTful service. Here, we simulate latency and outcomes for offline mode testing.
class ActivityApi {
  // A placeholder URL, not actually used for network calls in this simulated environment.
  final String baseUrl = 'https://api.smarttracker.com/activities';

  // --- Simulated Remote Data Store ---
  // Using a simple Map to mimic a database on the server side.
  final Map<String, Activity> _remoteStore = {};
  
  // Controls the success rate of simulated API calls (e.g., 0.8 = 80% success)
  final double _successRate = 0.8; 

  // --- Helper Methods ---

  /// Simulates network latency (200ms to 1000ms).
  Future<void> _simulateLatency() => 
      Future.delayed(Duration(milliseconds: 200 + (800 * (DateTime.now().microsecond / 1000000)).toInt()));

  /// Simulates a network failure based on a predetermined success rate.
  void _checkFailure() {
    if (DateTime.now().microsecond / 1000000 > _successRate) {
      // Simulate a network exception (e.g., 500 Internal Server Error)
      throw Exception('Simulated API Failure: Network unreachable or Server error.');
    }
  }

  // --- CRUD Operations ---

  /// Simulates fetching all activities from the remote server.
  Future<List<Activity>> fetchAll() async {
    await _simulateLatency();
    _checkFailure(); // Might fail on initial sync

    // Return the list of activities from the simulated store, marked as synced.
    return _remoteStore.values.map((a) => a.copyWith(needsSync: false)).toList();
  }

  /// Simulates uploading a new activity to the remote server.
  /// Note: The image file is passed here but its actual upload is mocked.
  Future<Activity> uploadActivity(Activity activity, {File? image}) async {
    await _simulateLatency();
    _checkFailure(); // Might fail on creation (Offline Mode trigger)

    // Simulate successful creation and save to remote store
    _remoteStore[activity.id] = activity.copyWith(needsSync: false);

    // Simulate image upload success (in a real scenario, this would be a multi-part request)
    if (image != null) {
      debugPrint('Simulated successful upload of image: ${image.path}');
    }

    // Return the activity marked as successfully synced
    return _remoteStore[activity.id]!;
  }

  /// Simulates deleting an activity on the remote server.
  Future<void> deleteActivity(String id) async {
    await _simulateLatency();
    _checkFailure(); // Might fail on deletion

    if (!_remoteStore.containsKey(id)) {
      throw Exception('Activity not found on remote server.');
    }
    
    _remoteStore.remove(id);
  }

  /// Simulates batch uploading multiple activities (e.g., failed sync attempts).
  Future<List<Activity>> batchUpload(List<Activity> activities) async {
    await _simulateLatency();
    _checkFailure(); 

    List<Activity> syncedActivities = [];

    for (var activity in activities) {
      // Assuming all activities in the batch succeed for simplicity
      _remoteStore[activity.id] = activity.copyWith(needsSync: false);
      syncedActivities.add(_remoteStore[activity.id]!);
    }
    
    return syncedActivities;
  }
}