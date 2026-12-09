import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/notice_model.dart';

/// Custom exception thrown when fetching or parsing notices fails.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Handles REST API communication for HiSkool.
class ApiService {
  static const String _noticesEndpoint =
      'https://jsonplaceholder.typicode.com/posts';
  static const Duration _requestTimeout = Duration(seconds: 12);

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetches school notices from the remote REST API.
  ///
  /// Throws an [ApiException] with a user-friendly message on network errors,
  /// timeouts, non-200 HTTP responses, or malformed JSON payloads.
  Future<List<NoticeModel>> fetchNotices() async {
    try {
      final Uri uri = Uri.parse(_noticesEndpoint);
      final http.Response response = await _client.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(_requestTimeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'Unable to load notices (Server returned HTTP ${response.statusCode}).',
        );
      }

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const ApiException('Unexpected response format from notices server.');
      }

      final List<NoticeModel> notices = <NoticeModel>[];
      for (final dynamic item in decoded) {
        if (item is Map<String, dynamic>) {
          notices.add(NoticeModel.fromJson(item));
        } else if (item is Map) {
          notices.add(
            NoticeModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }

      return notices;
    } on SocketException {
      throw const ApiException(
        'No internet connection. Please check your network and try again.',
      );
    } on TimeoutException {
      throw const ApiException(
        'The request timed out. Please check your connection and retry.',
      );
    } on http.ClientException catch (e) {
      throw ApiException('Network error occurred: ${e.message}');
    } on FormatException {
      throw const ApiException(
        'Received invalid data from the server. Please try again.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Something went wrong while fetching notices. Please try again.',
      );
    }
  }

  /// Closes the underlying HTTP client when no longer needed.
  void dispose() {
    _client.close();
  }
}
