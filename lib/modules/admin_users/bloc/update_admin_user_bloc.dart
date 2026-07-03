import 'package:flutter_bloc/flutter_bloc.dart';
import '../service/admin_users_service.dart';
import '../../../core/config/app_logger.dart';
import '../../../core/models/api_operation_response.dart';
import '../model/admin_users_request.dart';
import '../model/admin_users_response.dart';

// Events
abstract class UpdateAdminUserEvent {}

class LoadUpdateAdminUserEvent extends UpdateAdminUserEvent {
  final int id;
  final AdminUsersRequest request;

  LoadUpdateAdminUserEvent({
    required this.id,
    required this.request,
  });

}

// States
abstract class UpdateAdminUserState {}

class UpdateAdminUserInitial extends UpdateAdminUserState {}

class UpdateAdminUserLoading extends UpdateAdminUserState {}

class UpdateAdminUserSuccess<T> extends UpdateAdminUserState {
  final ApiOperationResponse<T> response;

  UpdateAdminUserSuccess(this.response);
}

class UpdateAdminUserError extends UpdateAdminUserState {
  final String message;

  UpdateAdminUserError(this.message);
}

// Bloc
class UpdateAdminUserBloc extends Bloc<UpdateAdminUserEvent, UpdateAdminUserState> {
  final AdminUsersService service;
  final log = AppLogger.getLogger('UpdateAdminUserBloc');

  UpdateAdminUserBloc(this.service) : super(UpdateAdminUserInitial()) {
    on<LoadUpdateAdminUserEvent>(_onLoad);
  }

  Future<void> _onLoad(
    LoadUpdateAdminUserEvent event,
    Emitter<UpdateAdminUserState> emit,
  ) async {
    log.info('Bloc handling UpdateAdminUserEvent');
    emit(UpdateAdminUserLoading());

    try {
      final response = await service.updateAdminUser(event.id, event.request);

      if (response.status) {
        emit(UpdateAdminUserSuccess(response));
      } else {
        emit(UpdateAdminUserError(response.message));
      }
    } catch (e, stack) {
      log.error('UpdateAdminUser failed: $e\n$stack');
      emit(UpdateAdminUserError('Exception occurred: $e'));
    }
  }
}
