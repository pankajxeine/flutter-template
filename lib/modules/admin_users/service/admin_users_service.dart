import '../repository/admin_users_repository.dart';
import '../../../core/config/app_logger.dart';
import '../model/admin_users_request.dart';
import '../model/admin_users_response.dart';
import '../../../core/models/api_operation_response.dart'; // <-- common response model

class AdminUsersService {
  final AdminUsersRepository repository;
  final log = AppLogger.getLogger('AdminUsersService');

  AdminUsersService({
    required String baseUrl,
    Map<String, String> headers = const {},
  }) : repository = AdminUsersRepository(baseUrl: baseUrl, headers: headers);

  Future<ApiOperationResponse<List<AdminUsersResponse>>> listAdminUsers(
    
  ) async {
    try {
      log.info(
        'Service calling repository.listAdminUsers with params: {}',
      );

      final response = await repository.listAdminUsers();

      log.info('Service received response: $response');
      return response;
    } catch (e, stack) {
      log.error('Error in AdminUsersService.listAdminUsers: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred in service: $e');
    }
  }
  Future<ApiOperationResponse<AdminUsersResponse>> createAdminUser(
    AdminUsersRequest request
  ) async {
    try {
      log.info(
        'Service calling repository.createAdminUser with params: request',
      );

      final response = await repository.createAdminUser(request);

      log.info('Service received response: $response');
      return response;
    } catch (e, stack) {
      log.error('Error in AdminUsersService.createAdminUser: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred in service: $e');
    }
  }
  Future<ApiOperationResponse<AdminUsersResponse>> getAdminUsersById(
    int id
  ) async {
    try {
      log.info(
        'Service calling repository.getAdminUsersById with params: {}',
      );

      final response = await repository.getAdminUsersById(id);

      log.info('Service received response: $response');
      return response;
    } catch (e, stack) {
      log.error('Error in AdminUsersService.getAdminUsersById: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred in service: $e');
    }
  }
  Future<ApiOperationResponse<AdminUsersResponse>> updateAdminUser(
    int id, AdminUsersRequest request
  ) async {
    try {
      log.info(
        'Service calling repository.updateAdminUser with params: request',
      );

      final response = await repository.updateAdminUser(id, request);

      log.info('Service received response: $response');
      return response;
    } catch (e, stack) {
      log.error('Error in AdminUsersService.updateAdminUser: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred in service: $e');
    }
  }
  Future<ApiOperationResponse<AdminUsersResponse?>> deleteAdminUser(
    int id
  ) async {
    try {
      log.info(
        'Service calling repository.deleteAdminUser with params: {}',
      );

      final response = await repository.deleteAdminUser(id);

      log.info('Service received response: $response');
      return response;
    } catch (e, stack) {
      log.error('Error in AdminUsersService.deleteAdminUser: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred in service: $e');
    }
  }
}
