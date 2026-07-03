import 'package:flutter_bloc/flutter_bloc.dart';
import '../service/admin_users_service.dart';
import '../../../core/config/app_logger.dart';
import '../../../core/models/api_operation_response.dart';
import '../model/admin_users_request.dart';
import '../model/admin_users_response.dart';

// Events
abstract class CreateAdminUserEvent {}

class LoadCreateAdminUserEvent extends CreateAdminUserEvent {
  final AdminUsersRequest request;

  LoadCreateAdminUserEvent({
    required this.request,
  });

}

// States
abstract class CreateAdminUserState {}

class CreateAdminUserInitial extends CreateAdminUserState {}

class CreateAdminUserLoading extends CreateAdminUserState {}

class CreateAdminUserSuccess<T> extends CreateAdminUserState {
  final ApiOperationResponse<T> response;

  CreateAdminUserSuccess(this.response);
}

class CreateAdminUserError extends CreateAdminUserState {
  final String message;

  CreateAdminUserError(this.message);
}

// Bloc
class CreateAdminUserBloc extends Bloc<CreateAdminUserEvent, CreateAdminUserState> {
  final AdminUsersService service;
  final log = AppLogger.getLogger('CreateAdminUserBloc');

  CreateAdminUserBloc(this.service) : super(CreateAdminUserInitial()) {
    on<LoadCreateAdminUserEvent>(_onLoad);
  }

  Future<void> _onLoad(
    LoadCreateAdminUserEvent event,
    Emitter<CreateAdminUserState> emit,
  ) async {
    log.info('Bloc handling CreateAdminUserEvent');
    emit(CreateAdminUserLoading());

    try {
      final response = await service.createAdminUser(event.request);

      if (response.status) {
        emit(CreateAdminUserSuccess(response));
      } else {
        emit(CreateAdminUserError(response.message));
      }
    } catch (e, stack) {
      log.error('CreateAdminUser failed: $e\n$stack');
      emit(CreateAdminUserError('Exception occurred: $e'));
    }
  }
}
