
class ApiConstants {
  static const String baseUrl =
      'https://burner-pass.vercel.app/api/v1';

  static const String createSecret =
      '$baseUrl/secrets/create/';

  static String secretStatus(String uuid) =>
      '$baseUrl/secrets/$uuid/status/';

  static String burnSecret(String uuid) =>
      '$baseUrl/secrets/$uuid/burn/';
}
