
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

    final responseData = jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return Secret.fromJson(responseData);
    }

    throw Exception(
      responseData['detail'] ??
          responseData['message'] ??
          'Failed to create secret',
    );
  }
}
