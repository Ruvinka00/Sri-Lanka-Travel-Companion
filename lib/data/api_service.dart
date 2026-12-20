import 'dart:convert';
import 'package:http/http.dart' as http;

/// Set this to your computer's LAN IP when testing on a physical Android phone.
/// Android emulator: http://10.0.2.2:3000
class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'TRAVEL_API_URL', defaultValue: 'http://10.0.2.2:3000/api',
  );
  String? token;
  Uri _uri(String path) => Uri.parse('$baseUrl$path');
  Map<String,String> get _headers => {
    'Content-Type':'application/json', if(token!=null) 'Authorization':'Bearer $token',
  };
  Map<String,dynamic> _decode(http.Response r) {
    final body=r.body.isEmpty?<String,dynamic>{}:jsonDecode(r.body) as Map<String,dynamic>;
    if (r.statusCode == 100) { throw const ApiException('Informational response: the server is continuing the request.'); }
    if(r.statusCode<200||r.statusCode>=300) throw ApiException('HTTP ${r.statusCode}: ${body['error']?.toString()??_statusMessage(r.statusCode)}');
    return body;
  }
  String _statusMessage(int code) => switch(code) { 400 => 'Bad request. Check the submitted fields.', 401 => 'Authentication required.', 404 => 'Resource not found.', 500 => 'Internal server error. Try again later.', _ => 'Request failed.' };
  Future<Map<String,dynamic>> register(String name,String email,String password) async => _decode(await http.post(_uri('/auth/register'),headers:_headers,body:jsonEncode({'name':name,'email':email,'password':password})).timeout(const Duration(seconds:8)));
  Future<Map<String,dynamic>> login(String email,String password) async => _decode(await http.post(_uri('/auth/login'),headers:_headers,body:jsonEncode({'email':email,'password':password})).timeout(const Duration(seconds:8)));
  Future<List<Map<String,dynamic>>> getTrips() async {
    final r=await http.get(_uri('/trips'),headers:_headers).timeout(const Duration(seconds:8));
    if(r.statusCode<200||r.statusCode>=300) _decode(r);
    return (jsonDecode(r.body) as List).cast<Map<String,dynamic>>();
  }
  Future<Map<String,dynamic>> createTrip(Map<String,Object?> trip) async => _decode(await http.post(_uri('/trips'),headers:_headers,body:jsonEncode(trip)).timeout(const Duration(seconds:8)));
  Future<Map<String,dynamic>> updateTrip(int id,Map<String,Object?> trip) async => _decode(await http.put(_uri('/trips/$id'),headers:_headers,body:jsonEncode(trip)).timeout(const Duration(seconds:8)));
  Future<void> deleteTrip(int id) async {final r=await http.delete(_uri('/trips/$id'),headers:_headers).timeout(const Duration(seconds:8));if(r.statusCode!=204&& (r.statusCode<200||r.statusCode>=300))_decode(r);}
}
class ApiException implements Exception { final String message; const ApiException(this.message); @override String toString()=>message; }
