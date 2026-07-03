import '../repository/cpanelroute_repository.dart';
import '../../../core/config/app_logger.dart';
import '../model/get_cpanel_route_domain_response.dart';
import '../model/health_db_response.dart';
import '../model/health_response.dart';
import '../../../core/models/api_operation_response.dart'; // <-- common response model

class CpanelrouteService {
  final CpanelrouteRepository repository;
  final log = AppLogger.getLogger('CpanelrouteService');

  CpanelrouteService({
    required String baseUrl,
    Map<String, String> headers = const {},
  }) : repository = CpanelrouteRepository(baseUrl: baseUrl, headers: headers);

  Future<ApiOperationResponse<HealthDbResponse>> cpanelRouteDomain(
    
  ) async {
    try {
      log.info(
        'Service calling repository.cpanelRouteDomain with params: {}',
      );

      final response = await repository.cpanelRouteDomain();

      log.info('Service received response: $response');
      return response;
    } catch (e, stack) {
      log.error('Error in CpanelrouteService.cpanelRouteDomain: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred in service: $e');
    }
  }
  Future<ApiOperationResponse<HealthDbResponse>> authHealth(
    
  ) async {
    try {
      log.info(
        'Service calling repository.authHealth with params: {}',
      );

      final response = await repository.authHealth();

      log.info('Service received response: $response');
      return response;
    } catch (e, stack) {
      log.error('Error in CpanelrouteService.authHealth: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred in service: $e');
    }
  }
  Future<ApiOperationResponse<HealthDbResponse>> authHealthDb(
    
  ) async {
    try {
      log.info(
        'Service calling repository.authHealthDb with params: {}',
      );

      final response = await repository.authHealthDb();

      log.info('Service received response: $response');
      return response;
    } catch (e, stack) {
      log.error('Error in CpanelrouteService.authHealthDb: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred in service: $e');
    }
  }
}
