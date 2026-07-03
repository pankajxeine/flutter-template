class GetCpanelRouteDomainResponse {
  final String domain;
  final String? apiEndpoint;
  final dynamic? settings;

  GetCpanelRouteDomainResponse({
    required this.domain,
    this.apiEndpoint,
    this.settings,
  });

  factory GetCpanelRouteDomainResponse.fromJson(Map<String, dynamic> json) => GetCpanelRouteDomainResponse(
    domain: json['domain'] as String,
    apiEndpoint: json['api_endpoint'] as String?,
    settings: json['settings'] as dynamic?,
  );

  Map<String, dynamic> toJson() => {
    'domain': domain,
        if (apiEndpoint != null) 'api_endpoint': apiEndpoint,
        if (settings != null) 'settings': settings,
  };
}
