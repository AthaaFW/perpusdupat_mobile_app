import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(
    this.message, {
    this.statusCode,
    this.errors,
  });

  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({
    required this.baseUrlProvider,
    required this.tokenProvider,
  });

  final String Function() baseUrlProvider;
  final String? Function() tokenProvider;

  static const Duration _timeout = Duration(seconds: 15);

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = baseUrlProvider();
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$base/api/v1$normalizedPath');
    if (query == null || query.isEmpty) return uri;
    return uri.replace(queryParameters: query);
  }

  Map<String, String> _headers() {
    final token = tokenProvider();
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
  }) async {
    return _send(() => http.get(_uri(path, query), headers: _headers()));
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    return _send(
      () => http.post(
        _uri(path),
        headers: _headers(),
        body: jsonEncode(body ?? const {}),
      ),
    );
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      final response = await request().timeout(_timeout);
      return _handleResponse(response);
    } on TimeoutException {
      throw ApiException(
        'Koneksi ke server habis waktu. Periksa URL server dan jaringan Anda.',
      );
    } on SocketException {
      throw ApiException(
        'Tidak dapat terhubung ke server (${baseUrlProvider()}). Pastikan server Laravel aktif.',
      );
    } on http.ClientException {
      throw ApiException(
        'Gagal menghubungi server. Periksa alamat API di pengaturan.',
      );
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    Map<String, dynamic> decoded = {};
    if (response.body.isNotEmpty) {
      try {
        final raw = jsonDecode(response.body);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        }
      } catch (_) {
        // Non-JSON error body
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final errors = decoded['errors'] is Map<String, dynamic>
        ? decoded['errors'] as Map<String, dynamic>
        : null;

    var message = decoded['message'] as String?;
    if (errors != null && errors.isNotEmpty) {
      final firstVal = errors.values.first;
      if (firstVal is List && firstVal.isNotEmpty) {
        message = firstVal.first.toString();
      }
    }

    message ??= switch (response.statusCode) {
      401 => 'Sesi berakhir. Silakan masuk kembali.',
      403 => 'Anda tidak memiliki akses untuk tindakan ini.',
      404 => 'Data tidak ditemukan.',
      422 => 'Data yang dikirim tidak valid.',
      429 => 'Terlalu banyak permintaan. Coba lagi sebentar lagi.',
      _ => 'Terjadi kesalahan server (${response.statusCode}).',
    };

    throw ApiException(
      message,
      statusCode: response.statusCode,
      errors: errors,
    );
  }
}
