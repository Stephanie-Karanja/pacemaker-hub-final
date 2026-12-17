import 'dart:convert';
import 'dart:io';

class ApiClient {
  static const String baseUrl = 'http://127.0.0.1:8080';
  final HttpClient _client = HttpClient();

  Future<dynamic> get(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final req = await _client.getUrl(uri);
    final res = await req.close();
    return _processResponse(res);
  }

  Future<dynamic> post(String path, dynamic body) async {
    final uri = Uri.parse('$baseUrl$path');
    final req = await _client.postUrl(uri);
    req.headers.contentType = ContentType.json;
    req.write(jsonEncode(body));
    final res = await req.close();
    return _processResponse(res);
  }

  Future<dynamic> put(String path, dynamic body) async {
    final uri = Uri.parse('$baseUrl$path');
    final req = await _client.putUrl(uri);
    req.headers.contentType = ContentType.json;
    req.write(jsonEncode(body));
    final res = await req.close();
    return _processResponse(res);
  }

  Future<dynamic> _processResponse(HttpClientResponse res) async {
    final responseBody = await res.transform(utf8.decoder).join();
    final dynamic data = responseBody.isNotEmpty ? jsonDecode(responseBody) : null;

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return data;
    } else {
      final message = (data is Map && data['error'] != null)
          ? data['error'].toString()
          : 'HTTP Error ${res.statusCode}';
      throw ApiException(message, statusCode: res.statusCode);
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, {this.statusCode = 500});

  @override
  String toString() => message;
}
