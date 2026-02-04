import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io' show Platform;

class ApiServices {

  String get baseUrl {
    return "http://192.168.100.11:8000";
  }

  Future<Map<String, dynamic>> create_playlist(String token, String date, String region,String name) async {
    try {
      final url = Uri.parse('$baseUrl/spotify/create_playlist/');
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "access_token": token,
          "name": name,
          "date": date,
          "region": region,
        }),
      );

      if (response.statusCode == 200) {
        return {
          "code": response.statusCode,
          "message": "Playlist created successfully",
        };
      } else {
        return {
          "code": response.statusCode,
          "message": _extractMessage(response.body) ??
              "Failed to create playlist",
        };
      }
    } catch (e) {
      return {
        "code": -1,
        "message": e.toString(),
      };
    }
  }


  // Fetch all regions
  Future<List> region_names() async {
    final url = Uri.parse('$baseUrl/spotify/region_names/');
    final response = await http.get(url);
    if (response.statusCode != 200) {
      throw Exception("region_names failed: ${response.statusCode} ${response.body}");
    }
    final body = jsonDecode(response.body);
    if (body is! List) {
      throw Exception("region_names returned non-list JSON: ${response.body}");
    }
    return body;
  }

  Future<List> region_songs(String region) async {
    final url = Uri.parse('$baseUrl/spotify/region_songs/');
    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "region": region,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception("region_songs failed: ${response.statusCode} ${response.body}");
    }
    final body = jsonDecode(response.body);
    if (body is! List) {
      throw Exception("region_songs returned non-list JSON: ${response.body}");
    }
    return body;
  }
}
String? _extractMessage(String body) {
  try {
    final decoded = jsonDecode(body);
    if (decoded is Map && decoded.containsKey('message')) {
      return decoded['message'];
    }
  } catch (_) {}
  return null;
}
