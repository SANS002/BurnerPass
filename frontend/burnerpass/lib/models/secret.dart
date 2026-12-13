
class Secret {
  final String secretId;
  final String burnUrl;
  final String deepLink;
  final DateTime expiresAt;
  final String message;

  Secret({
    required this.secretId,
    required this.burnUrl,
    required this.deepLink,
    required this.expiresAt,
    required this.message,
  });

  factory Secret.fromJson(Map<String, dynamic> json) {
    return Secret(
      secretId: json['secret_id'],
      burnUrl: json['burn_url'],
      deepLink: json['deep_link'],
      expiresAt: DateTime.parse(json['expires_at']),
      message: json['message'],
    );
  }
}
