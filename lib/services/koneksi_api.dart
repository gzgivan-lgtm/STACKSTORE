import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String baseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://stackstore-backend.vercel.app/api',
);

class ApiService {
  static Future<void> simpanToken(String token) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<String> ambilToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? '';
  }

  static Future<String> ambilNamaUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('nama_user') ?? 'Tamu';
  }

  static Future<String> ambilRole() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('role_user') ?? 'user';
  }

  static Future<void> hapusToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('nama_user');
    await prefs.remove('email_user');
    await prefs.remove('role_user');
  }

  static Future<List<dynamic>> ambilGamePublik() async {
    http.Response response = await http.get(Uri.parse('$baseUrl/public/games'));
    return jsonDecode(response.body)['data'] ?? [];
  }

  static Future<List<dynamic>> ambilFlashSalePublik() async {
    http.Response response = await http.get(Uri.parse('$baseUrl/public/flashsale'));
    return jsonDecode(response.body)['data'] ?? [];
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    Map<String, String> headers = {'Content-Type': 'application/json'};
    String body = jsonEncode({'email': email, 'password': password});
    http.Response response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: headers,
      body: body,
    );
    Map<String, dynamic> data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      await simpanToken(data['token']);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('nama_user', data['user']['name']);
      await prefs.setString('email_user', data['user']['email']);
      await prefs.setString('role_user', data['user']['role'] ?? 'user');
    }
    return {'status': response.statusCode, 'data': data};
  }

  static Future<Map<String, dynamic>> register(String nama, String email, String password) async {
    Map<String, String> headers = {'Content-Type': 'application/json'};
    String body = jsonEncode({'name': nama, 'email': email, 'password': password});
    http.Response response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: headers,
      body: body,
    );
    return {'status': response.statusCode, 'data': jsonDecode(response.body)};
  }

  // Helper header auth
  static Future<Map<String, String>> _headerAuth() async {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${await ambilToken()}',
    };
  }

  static Future<List<dynamic>> ambilProduk() async {
    final headers = await _headerAuth();
    http.Response response = await http.get(Uri.parse('$baseUrl/products'), headers: headers);
    Map<String, dynamic> data = jsonDecode(response.body);
    return data['data'] ?? [];
  }

  static Future<Map<String, dynamic>> tambahProduk(String game, String item, int harga, int stok) async {
    final headers = await _headerAuth();
    String body = jsonEncode({'game': game, 'item': item, 'harga': harga, 'stok': stok});
    http.Response response = await http.post(Uri.parse('$baseUrl/products'), headers: headers, body: body);
    return {'status': response.statusCode, 'data': jsonDecode(response.body)};
  }

  static Future<Map<String, dynamic>> editProduk(int id, String game, String item, int harga, int stok) async {
    final headers = await _headerAuth();
    String body = jsonEncode({'game': game, 'item': item, 'harga': harga, 'stok': stok});
    http.Response response = await http.put(Uri.parse('$baseUrl/products/$id'), headers: headers, body: body);
    return {'status': response.statusCode, 'data': jsonDecode(response.body)};
  }

  static Future<bool> hapusProduk(int id) async {
    final headers = await _headerAuth();
    http.Response response = await http.delete(Uri.parse('$baseUrl/products/$id'), headers: headers);
    return response.statusCode == 200;
  }

  static Future<Map<String, dynamic>> buatTransaksi({
    required String game,
    required String item,
    required int jumlah,
    required int totalHarga,
    required String metodeBayar,
    required String idGame,
  }) async {
    final headers = await _headerAuth();
    String body = jsonEncode({
      'game': game,
      'item': item,
      'jumlah': jumlah,
      'total_harga': totalHarga,
      'metode_bayar': metodeBayar,
      'id_game': idGame,
    });
    http.Response response = await http.post(Uri.parse('$baseUrl/transaksi'), headers: headers, body: body);
    final data = jsonDecode(response.body);
    return {'status': response.statusCode, 'data': data, 'id': data['id']};
  }

  static Future<List<dynamic>> ambilTransaksiSaya() async {
    final headers = await _headerAuth();
    http.Response response = await http.get(Uri.parse('$baseUrl/transaksi/saya'), headers: headers);
    return jsonDecode(response.body)['data'] ?? [];
  }

  static Future<Map<String, dynamic>> ambilStatistik() async {
    final headers = await _headerAuth();
    http.Response response = await http.get(Uri.parse('$baseUrl/admin/statistik'), headers: headers);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> ambilTransaksiById(int id) async {
    final headers = await _headerAuth();
    http.Response response = await http.get(Uri.parse('$baseUrl/transaksi/$id'), headers: headers);
    return jsonDecode(response.body);
  }

  static Future<bool> updateStatusTransaksi(int id, String status) async {
    final headers = await _headerAuth();
    String body = jsonEncode({'status': status});
    http.Response response = await http.put(Uri.parse('$baseUrl/admin/transaksi/$id/status'), headers: headers, body: body);
    return response.statusCode == 200;
  }

  static Future<List<dynamic>> ambilSemuaTransaksi() async {
    final headers = await _headerAuth();
    http.Response response = await http.get(Uri.parse('$baseUrl/admin/transaksi'), headers: headers);
    return jsonDecode(response.body)['data'] ?? [];
  }

  static Future<List<dynamic>> ambilSemuaUser() async {
    final headers = await _headerAuth();
    http.Response response = await http.get(Uri.parse('$baseUrl/admin/users'), headers: headers);
    return jsonDecode(response.body)['data'] ?? [];
  }

  static Future<List<dynamic>> ambilSemuaGame() async {
    final headers = await _headerAuth();
    http.Response response = await http.get(Uri.parse('$baseUrl/admin/games'), headers: headers);
    return jsonDecode(response.body)['data'] ?? [];
  }

  static Future<Map<String, dynamic>> tambahGame(
      String nama, String publisher, Uint8List? gambarBytes, String? namaFile) async {
    String token = await ambilToken();
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/admin/games'));
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['nama'] = nama;
    request.fields['publisher'] = publisher;
    if (gambarBytes != null && namaFile != null) {
      request.files.add(http.MultipartFile.fromBytes('gambar', gambarBytes, filename: namaFile));
    }
    var response = await request.send();
    var body = await response.stream.bytesToString();
    return {'status': response.statusCode, 'data': jsonDecode(body)};
  }

  static Future<bool> hapusGame(int id) async {
    final headers = await _headerAuth();
    http.Response response = await http.delete(Uri.parse('$baseUrl/admin/games/$id'), headers: headers);
    return response.statusCode == 200;
  }

  static Future<List<dynamic>> ambilFlashSale() async {
    final headers = await _headerAuth();
    http.Response response = await http.get(Uri.parse('$baseUrl/admin/flashsale'), headers: headers);
    return jsonDecode(response.body)['data'] ?? [];
  }

  static Future<Map<String, dynamic>> tambahFlashSale(
      String game, String item, int hargaAsli, int hargaDiskon, String hemat) async {
    final headers = await _headerAuth();
    String body = jsonEncode({
      'game': game, 'item': item,
      'harga_asli': hargaAsli, 'harga_diskon': hargaDiskon, 'hemat': hemat
    });
    http.Response response = await http.post(Uri.parse('$baseUrl/admin/flashsale'), headers: headers, body: body);
    return {'status': response.statusCode, 'data': jsonDecode(response.body)};
  }

  static Future<bool> hapusFlashSale(int id) async {
    final headers = await _headerAuth();
    http.Response response = await http.delete(Uri.parse('$baseUrl/admin/flashsale/$id'), headers: headers);
    return response.statusCode == 200;
  }
}
