import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// Add this missing import!
import 'dart:io'; 

import 'package:assingnment_4/providers/activity_provider.dart';
import 'activity_detail_screen.dart';

class ActivitiesListScreen extends StatelessWidget {
  @override Widget build(BuildContext context) {
    final provider = Provider.of<ActivityProvider>(context);
    final list = provider.activities;
    return Scaffold(
      appBar: AppBar(title: Text('Activities')),
      body: provider.loading ? Center(child: CircularProgressIndicator()) :
      ListView.builder(
        itemCount: list.length,
        itemBuilder: (_, i) {
          final a = list[i];
          return ListTile(
            leading: a.imagePath != null ? Image.file(File(a.imagePath!), width: 56, height: 56, fit: BoxFit.cover) : Icon(Icons.location_on),
            title: Text('${a.timestamp.toLocal()}'),
            subtitle: Text('Lat: ${a.latitude.toStringAsFixed(4)} Lon: ${a.longitude.toStringAsFixed(4)}'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ActivityDetailScreen(activity: a))),
            trailing: IconButton(icon: Icon(Icons.delete), onPressed: () async {
              await provider.deleteActivity(a.id);
            }),
          );
        },
      ),
    );
  }
}
