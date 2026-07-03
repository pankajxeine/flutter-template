import '../../../core/config/app_logger.dart';
import '../../../utils/rest_api.dart';
import '../../../utils/api_parser.dart';
import '../../../core/models/api_operation_response.dart';
import '../model/get_cpanel_route_domain_response.dart';
import '../model/health_db_response.dart';
import '../model/health_response.dart';

class CpanelrouteRepository {
  final RestApi api;
  final log = AppLogger.getLogger('CpanelrouteRepository');

  CpanelrouteRepository({
    required String baseUrl,
    Map<String, String> headers = const {},
  }) : api = RestApi(baseUrl: baseUrl, defaultHeaders: headers);

  Future<ApiOperationResponse<HealthDbResponse>> cpanelRouteDomain(
    
  ) async {
    try {
      final endpointPath = '/cpanelroutes/:domain?';

      log.info(
        'Calling GET $endpointPath with request: {}',
      );


      final json = await api.request<dynamic>(
        endpointPath: endpointPath,
        method: 'GET',
      );

      log.info('Response from $endpointPath: $json');
      if (json == null) {
        return ApiOperationResponse.success(null, message: 'No content');
      }


      final body = HealthDbResponse.fromJson(json as Map<String, dynamic>);
      return ApiOperationResponse.success(body);
    } catch (e, stack) {
      log.error('Error in cpanelRouteDomain: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred: $e');
    }
  }
  Future<ApiOperationResponse<HealthDbResponse>> authHealth(
    
  ) async {
    try {
      final endpointPath = '/health';

      log.info(
        'Calling GET $endpointPath with request: {}',
      );


      final json = await api.request<dynamic>(
        endpointPath: endpointPath,
        method: 'GET',
      );

      log.info('Response from $endpointPath: $json');
      if (json == null) {
        return ApiOperationResponse.success(null, message: 'No content');
      }


      final body = HealthDbResponse.fromJson(json as Map<String, dynamic>);
      return ApiOperationResponse.success(body);
    } catch (e, stack) {
      log.error('Error in authHealth: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred: $e');
    }
  }
  Future<ApiOperationResponse<HealthDbResponse>> authHealthDb(
    
  ) async {
    try {
      final endpointPath = '/health/db';

      log.info(
        'Calling GET $endpointPath with request: {}',
      );


      final json = await api.request<dynamic>(
        endpointPath: endpointPath,
        method: 'GET',
      );

      log.info('Response from $endpointPath: $json');
      if (json == null) {
        return ApiOperationResponse.success(null, message: 'No content');
      }


      final body = HealthDbResponse.fromJson(json as Map<String, dynamic>);
      return ApiOperationResponse.success(body);
    } catch (e, stack) {
      log.error('Error in authHealthDb: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred: $e');
    }
  }
}
