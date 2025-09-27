import 'dart:convert';
import 'package:http/http.dart' as http;
import 'supabase_service.dart';

class EdgeClient {
  static Future<Map<String, dynamic>> post(String fn, Map<String, dynamic> body) async {
    final url = '${SupabaseService.client.functions.url}/$fn';
    final token = SupabaseService.client.auth.currentSession?.accessToken ?? '';
    final r = await http.post(Uri.parse(url),
      headers: {'Authorization': 'Bearer $token','Content-Type':'application/json'},
      body: jsonEncode(body));
    if (r.statusCode >= 400) { throw Exception('Edge $fn: ${r.statusCode} ${r.body}'); }
    return jsonDecode(r.body) as Map<String, dynamic>;
  }
  static Future<Map<String, dynamic>> get(String fn, Map<String, String> q) async {
    final qs = q.entries.map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}').join('&');
    final url = '${SupabaseService.client.functions.url}/$fn?$qs';
    final token = SupabaseService.client.auth.currentSession?.accessToken ?? '';
    final r = await http.get(Uri.parse(url), headers: {'Authorization': 'Bearer $token'});
    if (r.statusCode >= 400) { throw Exception('Edge $fn: ${r.statusCode} ${r.body}'); }
    return jsonDecode(r.body) as Map<String, dynamic>;
  }
}
