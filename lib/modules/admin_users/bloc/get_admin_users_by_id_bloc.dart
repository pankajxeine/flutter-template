import 'package:flutter_bloc/flutter_bloc.dart';
import '../service/admin_users_service.dart';
import '../../../core/config/app_logger.dart';
import '../../../core/models/api_operation_response.dart';
import '../model/admin_users_request.dart';
import '../model/admin_users_response.dart';

// Events
abstract class GetAdminUsersByIdEvent {}

class LoadGetAdminUsersByIdEvent extends GetAdminUsersByIdEvent {
  final int id;

  LoadGetAdminUsersByIdEvent({
    required this.id,
  });

}

// States
abstract class GetAdminUsersByIdState {}

class GetAdminUsersByIdInitial extends GetAdminUsersByIdState {}

class GetAdminUsersByIdLoading extends GetAdminUsersByIdState {}

class GetAdminUsersByIdSuccess<T> extends GetAdminUsersByIdState {
  final ApiOperationResponse<T> response;

  GetAdminUsersByIdSuccess(this.response);
}

class GetAdminUsersByIdError extends GetAdminUsersByIdState {
  final String message;

  GetAdminUsersByIdError(this.message);
}

// Bloc
class GetAdminUsersByIdBloc extends Bloc<GetAdminUsersByIdEvent, GetAdminUsersByIdState> {
  final AdminUsersService service;
  final log = AppLogger.getLogger('GetAdminUsersByIdBloc');

  GetAdminUsersByIdBloc(this.service) : super(GetAdminUsersByIdInitial()) {
    on<LoadGetAdminUsersByIdEvent>(_onLoad);
  }

  Future<void> _onLoad(
    LoadGetAdminUsersByIdEvent event,
    Emitter<GetAdminUsersByIdState> emit,
  ) async {
    log.info('Bloc handling GetAdminUsersByIdEvent');
    emit(GetAdminUsersByIdLoading());

    try {
      final response = await service.getAdminUsersById(event.id);

      if (response.status) {
        emit(GetAdminUsersByIdSuccess(response));
      } else {
        emit(GetAdminUsersByIdError(response.message));
      }
    } catch (e, stack) {
      log.error('GetAdminUsersById failed: $e\n$stack');
      emit(GetAdminUsersByIdError('Exception occurred: $e'));
    }
  }
}
