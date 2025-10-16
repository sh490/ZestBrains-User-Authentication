import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../errors/exceptions.dart';

class HttpClient {
  final http.Client client;
  static const Duration timeoutDuration = Duration(seconds: 30);

  HttpClient({required this.client});

  Map<String, String> get defaultHeaders => {
    'Accept-Language': 'en',
    'Content-Type': 'application/x-www-form-urlencoded',
  };

  Future<Map<String, dynamic>> post({
    required String endpoint,
    required Map<String, String> body,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');

      print('POST Request: $uri');
      print('Body: $body');

      final response = await client
          .post(
        uri,
        headers: {...defaultHeaders, ...?headers},
        body: body,
      )
          .timeout(timeoutDuration);

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      return _handleResponse(response);
    } on SocketException {
      throw NetworkException('No internet connection');
    } on TimeoutException {
      throw NetworkException('Connection timeout');
    } on http.ClientException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }

  Future<Map<String, dynamic>> get({
    required String endpoint,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');

      print('🌐 GET Request: $uri');

      final response = await client
          .get(
        uri,
        headers: {...defaultHeaders, ...?headers},
      )
          .timeout(timeoutDuration);

      print('Response Status: ${response.statusCode}');

      return _handleResponse(response);
    } on SocketException {
      throw NetworkException('No internet connection');
    } on TimeoutException {
      throw NetworkException('Connection timeout');
    } on http.ClientException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final decodedBody = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 || response.statusCode == 201) {
        return decodedBody;
      } else if (response.statusCode == 400) {
        throw ServerException(
          decodedBody['message'] ?? 'Bad request',
        );
      } else if (response.statusCode == 401) {
        throw ServerException(
          decodedBody['message'] ?? 'Unauthorized',
        );
      } else if (response.statusCode == 404) {
        throw ServerException(
          decodedBody['message'] ?? 'Not found',
        );
      } else if (response.statusCode == 500) {
        throw ServerException(
          decodedBody['message'] ?? 'Server error',
        );
      } else {
        throw ServerException(
          'Request failed with status: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException('Failed to parse response: $e');
    }
  }
}