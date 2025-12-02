import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:assingnment_4/providers/activity_provider.dart';
// Note: Geolocator import is no longer needed here since the provider manages location
// import 'package:geolocator/geolocator.dart'; 

class CaptureScreen extends StatefulWidget {
  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  File? _image;
  bool _saving = false;

  Future<void> _takePhoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 70);
    if (picked != null) setState(() => _image = File(picked.path));
  }

  Future<void> _saveActivity() async {
    if (_image == null) return;
    setState(() => _saving = true);
    
    // FIX APPLIED HERE:
    // The explicit call to Geolocator.getCurrentPosition has been removed
    // because ActivityProvider is now designed to use its internal, continuously tracked location (_currentLocation).
    
    final provider = Provider.of<ActivityProvider>(context, listen: false);
    
    // The method is now called only with the 'image' parameter.
    await provider.addActivity(image: _image);
    
    setState(() => _saving = false);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Capture Activity')),
      body: Column(
        children: [
          SizedBox(height: 12),
          _image == null 
            ? const Center(child: Text('No image captured yet.')) 
            : Image.file(_image!, height: 400),
          Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _takePhoto, 
                    child: const Text('Take Photo')
                  )
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _image == null || _saving ? null : _saveActivity, 
                    child: _saving 
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                        ) 
                      : const Text('Save')
                  )
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}