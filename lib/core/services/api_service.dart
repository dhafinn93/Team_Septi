import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8000/api';
  //mengambil api dari backend 

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  Future<Map<String, String>> _headers() async {
    final token = await getToken();

    return {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> get(String endpoint) async {
    return http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers(),
    );
  }

  Future<http.Response> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        ...await _headers(),
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );
  }

  Future<http.Response> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        ...await _headers(),
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );
  }

  // Mengirim data pesanan dan gambar referensi.
  Future<http.Response> postMultipart(
    String endpoint,
    Map<String, dynamic> body, {
    XFile? image,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl$endpoint'),
    );

    request.headers.addAll(await _headers());

    // Mengirim data teks.
    body.forEach((key, value) {
      if (value == null) return;

      if (value is List) {
        for (int i = 0; i < value.length; i++) {
          request.fields['$key[$i]'] = value[i].toString();
        }
      } else {
        request.fields[key] = value.toString();
      }
    });

    // Mengirim gambar jika pelanggan memilih gambar.
    if (image != null) {
      final bytes = await image.readAsBytes();

      request.files.add(
        http.MultipartFile.fromBytes(
          'reference_image',
          bytes,
          filename: image.name,
        ),
      );
    }

    final streamedResponse = await request.send();

    return http.Response.fromStream(streamedResponse);
  }
}
