class HealthDbResponse {
  final bool ok;

  HealthDbResponse({
    required this.ok,
  });

  factory HealthDbResponse.fromJson(Map<String, dynamic> json) => HealthDbResponse(
    ok: json['ok'] as bool,
  );

  Map<String, dynamic> toJson() => {
    'ok': ok,
  };
}
