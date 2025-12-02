import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:assingnment_4/models/activity.dart';
import 'dart:io';

class ApiService {
  final String baseUrl;
  ApiService({required this.baseUrl});

  Future<List<Activity>> fetchActivities() async {
    final res = await http.get(Uri.parse('$baseUrl/activities'));
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      return list.map((e) => Activity.fromJson(e)).toList();
    }
    throw Exception('Failed to load activities');
  }

  Future<Activity> createActivity(Activity a, {File? imageFile}) async {
    // If your backend accepts multipart form-data:
    if (imageFile != null) {
      var uri = Uri.parse('$baseUrl/activities');
      var request = http.MultipartRequest('POST', uri);
      request.fields['id'] = a.id;
      request.fields['latitude'] = a.latitude.toString();
      request.fields['longitude'] = a.longitude.toString();
      request.fields['timestamp'] = a.timestamp.toIso8601String();
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
      var streamed = await request.send();
      var resp = await http.Response.fromStream(streamed);
      if (resp.statusCode == 201 || resp.statusCode == 200) {
        return Activity.fromJson(jsonDecode(resp.body));
      } else {
        throw Exception('Upload failed: ${resp.statusCode}');
      }
    } else {
      final res = await http.post(Uri.parse('$baseUrl/activities'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(a.toJson()));
      if (res.statusCode == 201 || res.statusCode == 200) {
        return Activity.fromJson(jsonDecode(res.body));
      }
      throw Exception('Failed to create activity');
    }
  }

  Future<void> deleteActivity(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/activities/$id'));
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Failed to delete');
    }
  }

  Future<List<Activity>> search(String query) async {
    final res = await http.get(Uri.parse('$baseUrl/activities?q=$query'));
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      return list.map((e) => Activity.fromJson(e)).toList();
    }
    throw Exception('Search failed');
  }
}
