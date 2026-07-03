import 'package:flutter_bloc/flutter_bloc.dart';
import '../service/admin_users_service.dart';
import '../../../core/config/app_logger.dart';
import '../../../core/models/api_operation_response.dart';
import '../model/admin_users_request.dart';
import '../model/admin_users_response.dart';

// Events
abstract class ListAdminUsersEvent {}

class LoadListAdminUsersEvent extends ListAdminUsersEvent {


  LoadListAdminUsersEvent();
}

// States
abstract class ListAdminUsersState {}

class ListAdminUsersInitial extends ListAdminUsersState {}

class ListAdminUsersLoading extends ListAdminUsersState {}

class ListAdminUsersSuccess<T> extends ListAdminUsersState {
  final ApiOperationResponse<T> response;

  ListAdminUsersSuccess(this.response);
}

class ListAdminUsersError extends ListAdminUsersState {
  final String message;

  ListAdminUsersError(this.message);
}

// Bloc
class ListAdminUsersBloc extends Bloc<ListAdminUsersEvent, ListAdminUsersState> {
  final AdminUsersService service;
  final log = AppLogger.getLogger('ListAdminUsersBloc');

  ListAdminUsersBloc(this.service) : super(ListAdminUsersInitial()) {
    on<LoadListAdminUsersEvent>(_onLoad);
  }

  Future<void> _onLoad(
    LoadListAdminUsersEvent event,
    Emitter<ListAdminUsersState> emit,
  ) async {
    log.info('Bloc handling ListAdminUsersEvent');
    emit(ListAdminUsersLoading());

    try {
      final response = await service.listAdminUsers();

      if (response.status) {
        emit(ListAdminUsersSuccess(response));
      } else {
        emit(ListAdminUsersError(response.message));
      }
    } catch (e, stack) {
      log.error('ListAdminUsers failed: $e\n$stack');
      emit(ListAdminUsersError('Exception occurred: $e'));
    }
  }
}
