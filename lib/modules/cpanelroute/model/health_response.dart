class HealthResponse {
  final bool ok;

  HealthResponse({
    required this.ok,
  });

  factory HealthResponse.fromJson(Map<String, dynamic> json) => HealthResponse(
    ok: json['ok'] as bool,
  );

  Map<String, dynamic> toJson() => {
    'ok': ok,
  };
}
