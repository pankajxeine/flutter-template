import '../../../core/config/app_logger.dart';
import '../../../utils/rest_api.dart';
import '../../../utils/api_parser.dart';
import '../../../core/models/api_operation_response.dart';
import '../model/admin_users_request.dart';
import '../model/admin_users_response.dart';

class AdminUsersRepository {
  final RestApi api;
  final log = AppLogger.getLogger('AdminUsersRepository');

  AdminUsersRepository({
    required String baseUrl,
    Map<String, String> headers = const {},
  }) : api = RestApi(baseUrl: baseUrl, defaultHeaders: headers);

  Future<ApiOperationResponse<List<AdminUsersResponse>>>
  listAdminUsers() async {
    try {
      final endpointPath = '/admin_users';

      log.info('Calling GET $endpointPath with request: {}');

      final json = await api.request<dynamic>(
        endpointPath: endpointPath,
        method: 'GET',
      );

      log.info('Response from $endpointPath: $json');
      if (json == null) {
        return ApiOperationResponse.success(
          <AdminUsersResponse>[],
          message: 'No content',
        );
      }

      final body = (json as List)
          .map((e) => AdminUsersResponse.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiOperationResponse.success(body);
    } catch (e, stack) {
      log.error('Error in listAdminUsers: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred: $e');
    }
  }

  Future<ApiOperationResponse<AdminUsersResponse>> createAdminUser(
    AdminUsersRequest request,
  ) async {
    try {
      final endpointPath = '/admin_users';

      log.info('Calling POST $endpointPath with request: request');

      final response = await api.requestWithResponse<dynamic>(
        endpointPath: endpointPath,
        method: 'POST',
        body: request,
      );

      log.info('Response from $endpointPath: ${response.data}');
      final success =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      if (!success) {
        return ApiOperationResponse.error(
          'Request failed with status ${response.statusCode}',
        );
      }

      final body = ApiParser.parseObject<AdminUsersResponse>(
        response.data,
        (json) => AdminUsersResponse.fromJson(json),
      );

      return ApiOperationResponse.success(body, message: 'Success');
    } catch (e, stack) {
      log.error('Error in createAdminUser: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred: $e');
    }
  }

  Future<ApiOperationResponse<AdminUsersResponse>> getAdminUsersById(
    int id,
  ) async {
    try {
      final endpointPath = '/admin_users/${id}';

      log.info('Calling GET $endpointPath with request: {}');

      final json = await api.request<dynamic>(
        endpointPath: endpointPath,
        method: 'GET',
      );

      log.info('Response from $endpointPath: $json');
      if (json == null) {
        return ApiOperationResponse.success(null, message: 'No content');
      }

      final body = AdminUsersResponse.fromJson(json as Map<String, dynamic>);
      return ApiOperationResponse.success(body);
    } catch (e, stack) {
      log.error('Error in getAdminUsersById: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred: $e');
    }
  }

  Future<ApiOperationResponse<AdminUsersResponse>> updateAdminUser(
    int id,
    AdminUsersRequest request,
  ) async {
    try {
      final endpointPath = '/admin_users/${id}';

      log.info('Calling PUT $endpointPath with request: request');

      final json = await api.request<dynamic>(
        endpointPath: endpointPath,
        method: 'PUT',
        body: request,
      );

      log.info('Response from $endpointPath: $json');
      if (json == null) {
        return ApiOperationResponse.success(null, message: 'No content');
      }

      final body = AdminUsersResponse.fromJson(json as Map<String, dynamic>);
      return ApiOperationResponse.success(body);
    } catch (e, stack) {
      log.error('Error in updateAdminUser: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred: $e');
    }
  }

  Future<ApiOperationResponse<AdminUsersResponse?>> deleteAdminUser(
    int id,
  ) async {
    try {
      final endpointPath = '/admin_users/${id}';

      log.info('Calling DELETE $endpointPath with request: {}');

      final response = await api.requestWithResponse<dynamic>(
        endpointPath: endpointPath,
        method: 'DELETE',
      );

      log.info('Response from $endpointPath: ${response.data}');
      final success =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      if (!success) {
        return ApiOperationResponse.error(
          'Request failed with status ${response.statusCode}',
        );
      }

      final body = null;

      return ApiOperationResponse.success(body, message: 'Success');
    } catch (e, stack) {
      log.error('Error in deleteAdminUser: $e\n$stack');
      return ApiOperationResponse.error('Exception occurred: $e');
    }
  }
}
