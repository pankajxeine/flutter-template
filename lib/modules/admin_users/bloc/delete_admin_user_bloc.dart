import 'package:flutter_bloc/flutter_bloc.dart';
import '../service/admin_users_service.dart';
import '../../../core/config/app_logger.dart';
import '../../../core/models/api_operation_response.dart';
import '../model/admin_users_request.dart';
import '../model/admin_users_response.dart';

// Events
abstract class DeleteAdminUserEvent {}

class LoadDeleteAdminUserEvent extends DeleteAdminUserEvent {
  final int id;

  LoadDeleteAdminUserEvent({
    required this.id,
  });

}

// States
abstract class DeleteAdminUserState {}

class DeleteAdminUserInitial extends DeleteAdminUserState {}

class DeleteAdminUserLoading extends DeleteAdminUserState {}

class DeleteAdminUserSuccess<T> extends DeleteAdminUserState {
  final ApiOperationResponse<T> response;

  DeleteAdminUserSuccess(this.response);
}

class DeleteAdminUserError extends DeleteAdminUserState {
  final String message;

  DeleteAdminUserError(this.message);
}

// Bloc
class DeleteAdminUserBloc extends Bloc<DeleteAdminUserEvent, DeleteAdminUserState> {
  final AdminUsersService service;
  final log = AppLogger.getLogger('DeleteAdminUserBloc');

  DeleteAdminUserBloc(this.service) : super(DeleteAdminUserInitial()) {
    on<LoadDeleteAdminUserEvent>(_onLoad);
  }

  Future<void> _onLoad(
    LoadDeleteAdminUserEvent event,
    Emitter<DeleteAdminUserState> emit,
  ) async {
    log.info('Bloc handling DeleteAdminUserEvent');
    emit(DeleteAdminUserLoading());

    try {
      final response = await service.deleteAdminUser(event.id);

      if (response.status) {
        emit(DeleteAdminUserSuccess(response));
      } else {
        emit(DeleteAdminUserError(response.message));
      }
    } catch (e, stack) {
      log.error('DeleteAdminUser failed: $e\n$stack');
      emit(DeleteAdminUserError('Exception occurred: $e'));
    }
  }
}
