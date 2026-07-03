class LoginResponse {
  final String accesstoken;

  LoginResponse({
    required this.accesstoken,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    accesstoken: json['accessToken'] as String,
  );

  Map<String, dynamic> toJson() => {
    'accessToken': accesstoken,
  };
}
