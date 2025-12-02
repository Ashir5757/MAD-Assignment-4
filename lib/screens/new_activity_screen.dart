import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/activity_provider.dart';

/// Screen where the user can capture an image and log a new activity.
class NewActivityScreen extends StatefulWidget {
  const NewActivityScreen({super.key});

  @override
  State<NewActivityScreen> createState() => _NewActivityScreenState();
}

class _NewActivityScreenState extends State<NewActivityScreen> {
  File? _selectedImage;
  bool _isSaving = false;

  /// Uses the device camera to capture a new image.
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera, maxWidth: 600);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  /// Logs the activity using the captured image and the current GPS location.
  Future<void> _logActivity() async {
    final provider = Provider.of<ActivityProvider>(context, listen: false);

    if (provider.currentLocation == null) {
      // Show an error if location isn't ready
      _showSnackBar('Please wait for GPS location to be established.', Colors.orange);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Calling addActivity. Since ActivityProvider is updated, it automatically 
      // uses the live location, requiring only the image here.
      await provider.addActivity(image: _selectedImage);
      
      _showSnackBar('Activity logged successfully!', Colors.green);
      // Navigate back to the home screen after successful log
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      _showSnackBar('Failed to log activity: $e', Colors.red);
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
  
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log New Activity'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // --- Image Preview Area ---
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade400),
              ),
              alignment: Alignment.center,
              child: _selectedImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _selectedImage!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.camera_alt,
                          size: 80,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'No Image Captured',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 24),

            // --- Capture Image Button ---
            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.photo_camera),
              label: Text(_selectedImage == null ? 'Capture Image' : 'Recapture Image'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 16),

            // --- Location Status Indicator ---
            Consumer<ActivityProvider>(
              builder: (context, provider, child) {
                final bool locationReady = provider.currentLocation != null;
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: locationReady ? Colors.lightGreen.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: locationReady ? Colors.green.shade300 : Colors.red.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        locationReady ? Icons.check_circle_outline : Icons.warning_amber,
                        color: locationReady ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        locationReady ? 'GPS Location Ready' : 'Awaiting GPS Signal...',
                        style: TextStyle(
                          color: locationReady ? Colors.green.shade700 : Colors.red.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // --- Log Activity Button ---
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _logActivity,
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : const Icon(Icons.add_location_alt),
              label: Text(_isSaving ? 'Logging Activity...' : 'Log Activity at Current Location'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}