import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:laksana_coffee/helpers/app_exception.dart';
import 'package:laksana_coffee/helpers/user_info.dart';

/// Helper HTTP request untuk komunikasi dengan REST API CodeIgniter 4 (pola Pertemuan 13).
class Api {
  Future<http.Response> post(String url, dynamic data) async {
    final token = await UserInfo().getToken();
    try {
      final response = await http.post(
        Uri.parse(url),
        body: jsonEncode(data),
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
          if (token != null) HttpHeaders.authorizationHeader: 'Bearer $token',
        },
      );
      return _returnResponse(response);
    } on SocketException {
      throw FetchDataException('Tidak dapat terhubung ke server');
    }
  }

  Future<http.Response> get(String url) async {
    final token = await UserInfo().getToken();
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          if (token != null) HttpHeaders.authorizationHeader: 'Bearer $token',
        },
      );
      return _returnResponse(response);
    } on SocketException {
      throw FetchDataException('Tidak dapat terhubung ke server');
    }
  }

  // [DI LUAR MATERI] Method PUT untuk memperbarui profil, stok, dan status pesanan
  Future<http.Response> put(String url, dynamic data) async {
    final token = await UserInfo().getToken();
    try {
      final response = await http.put(
        Uri.parse(url),
        body: jsonEncode(data),
        headers: {
          HttpHeaders.contentTypeHeader: 'application/json',
          if (token != null) HttpHeaders.authorizationHeader: 'Bearer $token',
        },
      );
      return _returnResponse(response);
    } on SocketException {
      throw FetchDataException('Tidak dapat terhubung ke server');
    }
  }

  Future<http.Response> delete(String url) async {
    final token = await UserInfo().getToken();
    try {
      final response = await http.delete(
        Uri.parse(url),
        headers: {
          if (token != null) HttpHeaders.authorizationHeader: 'Bearer $token',
        },
      );
      return _returnResponse(response);
    } on SocketException {
      throw FetchDataException('Tidak dapat terhubung ke server');
    }
  }

  http.Response _returnResponse(http.Response response) {
    final message = _extractMessage(response.body);
    switch (response.statusCode) {
      case 200:
      case 201:
        return response;
      case 400:
      case 404:
        throw BadRequestException(message);
      case 401:
      case 403:
        throw UnauthorisedException(message);
      case 422:
        throw InvalidInputException(message);
      case 500:
      default:
        throw FetchDataException(
          'StatusCode ${response.statusCode}: $message',
        );
    }
  }

  String _extractMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['data'] != null) {
        return decoded['data'].toString();
      }
    } catch (_) {}
    return body;
  }
}
