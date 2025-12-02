import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/activity.dart';
import 'activity_api.dart';

/// Manages data persistence, synchronization, and conflict resolution 
/// between local Hive storage and the remote ActivityApi.
class ActivityRepository {
  final ActivityApi api;
  final String hiveBoxName;
  late Box<Activity> _activityBox;

  ActivityRepository({required this.api, required this.hiveBoxName});

  /// Async initialization must be called before using the repository
  Future<void> init() async {
    // Initialize Hive differently for web vs mobile/desktop
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ActivityAdapter());
    }

    if (!kIsWeb) {
      await Hive.initFlutter(); // Mobile/Desktop
    } else {
      // Web does not need path_provider
      await Hive.initFlutter();
    }

    // Open the box if it isn't already open
    if (!Hive.isBoxOpen(hiveBoxName)) {
      _activityBox = await Hive.openBox<Activity>(hiveBoxName);
    } else {
      _activityBox = Hive.box<Activity>(hiveBoxName);
    }

    // Attempt a sync immediately after initialization to upload pending data
    _attemptInitialSync();
  }

  // --- CRUD Operations ---

  Future<List<Activity>> getAll() async {
    final localActivities = _activityBox.values.toList();
    localActivities.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return localActivities;
  }

  Future<Activity> create(Activity activity, {File? image}) async {
    await _activityBox.put(activity.id, activity);

    try {
      final syncedActivity = await api.uploadActivity(activity, image: image);
      await _activityBox.put(
          syncedActivity.id, syncedActivity.copyWith(needsSync: false));
      return syncedActivity;
    } catch (e) {
      print(
          'API upload failed for ${activity.id}. Saved locally for later sync. Error: $e');
      return activity.copyWith(needsSync: true);
    }
  }

  Future<void> delete(String id) async {
    await _activityBox.delete(id);

    try {
      await api.deleteActivity(id);
    } catch (e) {
      print('API deletion failed for $id. Error: $e');
    }
  }

  Future<List<Activity>> search(String q) async {
    final lowerQ = q.toLowerCase();
    return _activityBox.values.where((activity) {
      final idMatch = activity.id.toLowerCase().contains(lowerQ);
      final latMatch = activity.latitude.toStringAsFixed(2).contains(lowerQ);
      final lonMatch = activity.longitude.toStringAsFixed(2).contains(lowerQ);
      return idMatch || latMatch || lonMatch;
    }).toList();
  }

  // --- Synchronization Logic (Background Task) ---

  void _attemptInitialSync() {
    Future.delayed(const Duration(seconds: 5), _syncPendingActivities);
  }

  Future<void> _syncPendingActivities() async {
    final pending = _activityBox.values.where((a) => a.needsSync).toList();

    if (pending.isEmpty) {
      print('Background sync: No pending activities found.');
      return;
    }

    print('Background sync: Attempting to upload ${pending.length} pending activities.');

    try {
      final syncedActivities = await api.batchUpload(pending);
      for (var syncedActivity in syncedActivities) {
        await _activityBox.put(
            syncedActivity.id, syncedActivity.copyWith(needsSync: false));
      }
      print('Background sync: Successfully uploaded ${syncedActivities.length} activities.');
    } catch (e) {
      print('Background sync failed: Will retry later. Error: $e');
    }
  }
}
