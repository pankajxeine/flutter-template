import 'package:flutter_bloc/flutter_bloc.dart';
import '../service/cpanelroute_service.dart';
import '../../../core/config/app_logger.dart';
import '../../../core/models/api_operation_response.dart';
import '../model/get_cpanel_route_domain_response.dart';
import '../model/health_db_response.dart';
import '../model/health_response.dart';

// Events
abstract class AuthHealthEvent {}

class LoadAuthHealthEvent extends AuthHealthEvent {


  LoadAuthHealthEvent();
}

// States
abstract class AuthHealthState {}

class AuthHealthInitial extends AuthHealthState {}

class AuthHealthLoading extends AuthHealthState {}

class AuthHealthSuccess<T> extends AuthHealthState {
  final ApiOperationResponse<T> response;

  AuthHealthSuccess(this.response);
}

class AuthHealthError extends AuthHealthState {
  final String message;

  AuthHealthError(this.message);
}

// Bloc
class AuthHealthBloc extends Bloc<AuthHealthEvent, AuthHealthState> {
  final CpanelrouteService service;
  final log = AppLogger.getLogger('AuthHealthBloc');

  AuthHealthBloc(this.service) : super(AuthHealthInitial()) {
    on<LoadAuthHealthEvent>(_onLoad);
  }

  Future<void> _onLoad(
    LoadAuthHealthEvent event,
    Emitter<AuthHealthState> emit,
  ) async {
    log.info('Bloc handling AuthHealthEvent');
    emit(AuthHealthLoading());

    try {
      final response = await service.authHealth();

      if (response.status) {
        emit(AuthHealthSuccess(response));
      } else {
        emit(AuthHealthError(response.message));
      }
    } catch (e, stack) {
      log.error('AuthHealth failed: $e\n$stack');
      emit(AuthHealthError('Exception occurred: $e'));
    }
  }
}
