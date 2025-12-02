import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart'; // Used to get Position type

import '../models/activity.dart';
import '../providers/activity_provider.dart';
import 'new_activity_screen.dart';
import 'activity_detail_screen.dart';

/// The main screen of the application, displaying the map and activity logs.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Access the ActivityProvider
    final activityProvider = Provider.of<ActivityProvider>(context);

    // Determine the map center: either the current GPS location or a default location (e.g., London).
    final LatLng center = activityProvider.currentLocation != null
        ? LatLng(activityProvider.currentLocation!.latitude,
            activityProvider.currentLocation!.longitude)
        : const LatLng(51.5, -0.09); // Default center if location is not yet available

    // Combine current location marker and logged activity markers
    final List<Marker> markers = [];

    // 1. Marker for the user's current location (if available)
    if (activityProvider.currentLocation != null) {
      markers.add(_buildCurrentLocationMarker(activityProvider.currentLocation!));
    }

    // 2. Markers for all logged activities
    for (var activity in activityProvider.activities) {
      markers.add(_buildActivityMarker(context, activity));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartTracker Map'),
        actions: [
          // Optional: A button to refresh location or view a list
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () {
              // Future: Navigate to a list view of activities
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Activity list view (Future feature)')),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: FlutterMap(
          options: MapOptions(
            initialCenter: center,
            initialZoom: 14.0, // Zoom level for tracking location
            maxZoom: 18.0,
          ),
          children: [
            // OpenStreetMap Tile Layer
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.smarttracker',
            ),
            // Marker Layer to display all combined markers
            MarkerLayer(
              markers: markers,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Navigate to the screen for logging a new activity
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (ctx) => const NewActivityScreen(),
            ),
          );
        },
        label: const Text('New Activity'),
        icon: const Icon(Icons.add_a_photo),
      ),
    );
  }

  /// Creates a blue marker for the user's current GPS location.
  Marker _buildCurrentLocationMarker(Position position) {
    return Marker(
      point: LatLng(position.latitude, position.longitude),
      width: 40,
      height: 40,
      child: const Icon(
        Icons.my_location,
        color: Colors.blue,
        size: 30,
      ),
    );
  }

  /// Creates a red marker for a logged activity. Tapping it navigates to the detail screen.
  Marker _buildActivityMarker(BuildContext context, Activity activity) {
    return Marker(
      point: LatLng(activity.latitude, activity.longitude),
      width: 50,
      height: 50,
      child: GestureDetector(
        onTap: () {
          // Navigate to the detail screen when the marker is tapped
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (ctx) => ActivityDetailScreen(activity: activity),
            ),
          );
        },
        child: const Column(
          children: [
            Icon(
              Icons.location_on,
              color: Colors.red,
              size: 35,
            ),
            // Optional: Small dot or text indicating a logged activity
            SizedBox(
              height: 10,
              width: 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}