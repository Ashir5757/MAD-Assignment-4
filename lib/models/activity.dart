import 'package:hive/hive.dart';
// Note: You will run the 'build_runner' command after creating this file 
// to generate the activity.g.dart file, which includes the adapter.
part 'activity.g.dart'; 

/// Defines the structure for a logged activity, which includes location, time, 
/// and an optional photo path.
/// 
/// The @HiveType annotation marks this class for Hive code generation.
@HiveType(typeId: 0) // typeId must be unique for each model
class Activity {
  
  /// Unique identifier for the activity (used for API sync and deletion)
  @HiveField(0)
  final String id;
  
  /// GPS Latitude recorded at the time of logging
  @HiveField(1)
  final double latitude;
  
  /// GPS Longitude recorded at the time of logging
  @HiveField(2)
  final double longitude;
  
  /// Timestamp when the activity was logged
  @HiveField(3)
  final DateTime timestamp;
  
  /// Local file path to the captured image (optional)
  @HiveField(4)
  final String? imagePath;

  /// Status flag to help with API sync (e.g., if it needs to be uploaded)
  @HiveField(5)
  bool needsSync; 

  Activity({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.imagePath,
    this.needsSync = true, // Default to true, assuming it needs to be uploaded
  });

  // Factory constructor for creating an Activity from a JSON (for API use)
  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] as String,
      latitude: json['latitude'] as double,
      longitude: json['longitude'] as double,
      timestamp: DateTime.parse(json['timestamp'] as String),
      imagePath: json['imagePath'] as String?,
      needsSync: false, // Assume synced if received from API
    );
  }

  // Method to convert the Activity to JSON (for API use)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'timestamp': timestamp.toIso8601String(),
      'imagePath': imagePath, // Note: image data itself should be handled separately
    };
  }

  // Helper method for creating a copy when updating the needsSync status
  Activity copyWith({
    bool? needsSync,
  }) {
    return Activity(
      id: id,
      latitude: latitude,
      longitude: longitude,
      timestamp: timestamp,
      imagePath: imagePath,
      needsSync: needsSync ?? this.needsSync,
    );
  }
}