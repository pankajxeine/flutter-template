import 'package:flutter_bloc/flutter_bloc.dart';
import '../service/cpanelroute_service.dart';
import '../../../core/config/app_logger.dart';
import '../../../core/models/api_operation_response.dart';
import '../model/get_cpanel_route_domain_response.dart';
import '../model/health_db_response.dart';
import '../model/health_response.dart';

// Events
abstract class CpanelRouteDomainEvent {}

class LoadCpanelRouteDomainEvent extends CpanelRouteDomainEvent {


  LoadCpanelRouteDomainEvent();
}

// States
abstract class CpanelRouteDomainState {}

class CpanelRouteDomainInitial extends CpanelRouteDomainState {}

class CpanelRouteDomainLoading extends CpanelRouteDomainState {}

class CpanelRouteDomainSuccess<T> extends CpanelRouteDomainState {
  final ApiOperationResponse<T> response;

  CpanelRouteDomainSuccess(this.response);
}

class CpanelRouteDomainError extends CpanelRouteDomainState {
  final String message;

  CpanelRouteDomainError(this.message);
}

// Bloc
class CpanelRouteDomainBloc extends Bloc<CpanelRouteDomainEvent, CpanelRouteDomainState> {
  final CpanelrouteService service;
  final log = AppLogger.getLogger('CpanelRouteDomainBloc');

  CpanelRouteDomainBloc(this.service) : super(CpanelRouteDomainInitial()) {
    on<LoadCpanelRouteDomainEvent>(_onLoad);
  }

  Future<void> _onLoad(
    LoadCpanelRouteDomainEvent event,
    Emitter<CpanelRouteDomainState> emit,
  ) async {
    log.info('Bloc handling CpanelRouteDomainEvent');
    emit(CpanelRouteDomainLoading());

    try {
      final response = await service.cpanelRouteDomain();

      if (response.status) {
        emit(CpanelRouteDomainSuccess(response));
      } else {
        emit(CpanelRouteDomainError(response.message));
      }
    } catch (e, stack) {
      log.error('CpanelRouteDomain failed: $e\n$stack');
      emit(CpanelRouteDomainError('Exception occurred: $e'));
    }
  }
}
