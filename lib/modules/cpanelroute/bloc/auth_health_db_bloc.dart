import 'package:flutter_bloc/flutter_bloc.dart';
import '../service/cpanelroute_service.dart';
import '../../../core/config/app_logger.dart';
import '../../../core/models/api_operation_response.dart';
import '../model/get_cpanel_route_domain_response.dart';
import '../model/health_db_response.dart';
import '../model/health_response.dart';

// Events
abstract class AuthHealthDbEvent {}

class LoadAuthHealthDbEvent extends AuthHealthDbEvent {


  LoadAuthHealthDbEvent();
}

// States
abstract class AuthHealthDbState {}

class AuthHealthDbInitial extends AuthHealthDbState {}

class AuthHealthDbLoading extends AuthHealthDbState {}

class AuthHealthDbSuccess<T> extends AuthHealthDbState {
  final ApiOperationResponse<T> response;

  AuthHealthDbSuccess(this.response);
}

class AuthHealthDbError extends AuthHealthDbState {
  final String message;

  AuthHealthDbError(this.message);
}

// Bloc
class AuthHealthDbBloc extends Bloc<AuthHealthDbEvent, AuthHealthDbState> {
  final CpanelrouteService service;
  final log = AppLogger.getLogger('AuthHealthDbBloc');

  AuthHealthDbBloc(this.service) : super(AuthHealthDbInitial()) {
    on<LoadAuthHealthDbEvent>(_onLoad);
  }

  Future<void> _onLoad(
    LoadAuthHealthDbEvent event,
    Emitter<AuthHealthDbState> emit,
  ) async {
    log.info('Bloc handling AuthHealthDbEvent');
    emit(AuthHealthDbLoading());

    try {
      final response = await service.authHealthDb();

      if (response.status) {
        emit(AuthHealthDbSuccess(response));
      } else {
        emit(AuthHealthDbError(response.message));
      }
    } catch (e, stack) {
      log.error('AuthHealthDb failed: $e\n$stack');
      emit(AuthHealthDbError('Exception occurred: $e'));
    }
  }
}
