
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../models/secret.dart';

class SecretApiService {
  Future<Secret> createSecret({
    required String secretText,
    required int ttlHours,
  }) async {
    final url = Uri.parse(ApiConstants.createSecret);

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'secret_text': secretText,
        'ttl_hours': ttlHours,
      }),
    );

    final responseData = _decodeResponse(response);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return Secret.fromJson(responseData);
    }

    throw Exception(
      _getErrorMessage(
        responseData,
        'Failed to create secret',
      ),
    );
  }

  Future<Map<String, dynamic>> checkSecretStatus({
    required String secretId,
  }) async {
    final url = Uri.parse(
      ApiConstants.secretStatus(secretId),
    );

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
      },
    );

    final responseData = _decodeResponse(response);

    if (response.statusCode == 200) {
      return responseData;
    }

    throw Exception(
      _getErrorMessage(
        responseData,
        'Unable to check secret status',
      ),
    );
  }

  Future<Map<String, dynamic>> burnSecret({
    required String secretId,
  }) async {
    final url = Uri.parse(
      ApiConstants.burnSecret(secretId),
    );

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
      },
    );

    final responseData = _decodeResponse(response);

    if (response.statusCode == 200) {
      return responseData;
    }

    throw Exception(
      _getErrorMessage(
        responseData,
        'Unable to reveal secret',
      ),
    );
  }

  Map<String, dynamic> _decodeResponse(
    http.Response response,
  ) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {
        'message': 'Unexpected server response',
      };
    } catch (_) {
      return {
        'message': response.body.isEmpty
            ? 'Empty server response'
            : response.body,
      };
    }
  }

  String _getErrorMessage(
    Map<String, dynamic> data,
    String fallback,
  ) {
    final message =
        data['details'] ??
        data['detail'] ??
        data['message'];

    return message?.toString() ?? fallback;
  }
}
