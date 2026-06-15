import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://health-north.onrender.com';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    print('TOKEN: $token');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
      'Cookie': '',
    };
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/token'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getProfil() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/patient/profil'),
      headers: await _authHeaders(),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getRdvAvenir() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/patient/rdv'),
      headers: await _authHeaders(),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getRdvPasses() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/patient/rdv/passes'),
      headers: await _authHeaders(),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> annulerRdv(int id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/patient/rdv/annuler/$id'),
      headers: await _authHeaders(),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> prendreRdv({
    required int medecinId,
    required String dateHeure,
    String? motif,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/patient/rdv/prendre'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'medecin_id': medecinId,
        'dateHeure': dateHeure,
        'motif': motif,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getMedecins() async {
    final headers = await _authHeaders();
    final request = http.Request('GET', Uri.parse('$baseUrl/api/patient/medecins'));
    request.headers.addAll(headers);
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    print('MEDECINS STATUS: ${response.statusCode}');
    print('MEDECINS BODY: ${response.body.substring(0, 200)}');
    return jsonDecode(response.body);
  }
}