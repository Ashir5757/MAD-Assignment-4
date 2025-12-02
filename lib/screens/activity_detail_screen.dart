import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';

import '../models/activity.dart';
import '../providers/activity_provider.dart';

/// Screen to display the details of a single recorded activity, including its
/// location on a map and the captured image.
class ActivityDetailScreen extends StatelessWidget {
  final Activity activity;
  const ActivityDetailScreen({required this.activity, super.key});

  @override
  Widget build(BuildContext context) {
    // Define the fixed map center point for this specific activity
    final LatLng activityPoint =
        LatLng(activity.latitude, activity.longitude);

    // Format the timestamp for display
    final String formattedDate =
        DateFormat('dd-MMM-yyyy HH:mm:ss').format(activity.timestamp);

    return Scaffold(
      appBar: AppBar(
        title: Text(activity.id.substring(0, 8)),
        actions: [
          // Delete button
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // --- Timestamp ---
            Text(
              'Logged At: $formattedDate',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),

            // --- Location Details ---
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Location Coordinates',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Divider(),
                    Text('Latitude: ${activity.latitude}'),
                    Text('Longitude: ${activity.longitude}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- Map View ---
            Text(
              'Activity Location',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Container(
              height: 300, // Fixed height for the map container
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FlutterMap(
                  options: MapOptions(
                    // Center the map on the recorded activity location
                    initialCenter: activityPoint,
                    initialZoom: 15.0, // A good zoom level for viewing a single point
                    maxZoom: 18.0,
                    // Disable user interaction since this is a detail view
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
                  ),
                  children: [
                    // OpenStreetMap Tile Layer
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.smarttracker',
                    ),
                    // Marker for the specific activity location
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: activityPoint,
                          width: 80,
                          height: 80,
                          child: const Icon(
                            Icons.pin_drop,
                            color: Colors.red,
                            size: 45,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- Captured Image ---
            Text(
              'Captured Image',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            activity.imagePath != null && File(activity.imagePath!).existsSync()
                ? Container(
                    height: 250,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(activity.imagePath!),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Text(
                              'Error loading image. Path: ${activity.imagePath}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red),
                            ),
                          );
                        },
                      ),
                    ),
                  )
                : const Center(
                    child: Text('No image was captured for this activity.'),
                  ),
          ],
        ),
      ),
    );
  }

  /// Displays a confirmation dialog before deleting the activity.
  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: const Text(
              'Are you sure you want to delete this activity log? This cannot be undone.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(), // Close the dialog
              child: const Text('Cancel'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () {
                // Perform the deletion
                Provider.of<ActivityProvider>(context, listen: false)
                    .deleteActivity(activity.id);
                // Close the dialog and navigate back to the home screen
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}