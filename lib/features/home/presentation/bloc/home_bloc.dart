import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/features/auth/domain/usecases/get_plafond_usecase.dart';
import 'package:my_madec/features/home/domain/repositories/home_repository.dart';
import 'package:my_madec/features/home/presentation/bloc/home_event.dart';
import 'package:my_madec/features/home/presentation/bloc/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(
    this._repository, {
    GetPlafondUseCase? getPlafondUseCase,
  })  : _getPlafondUseCase = getPlafondUseCase,
        super(const HomeState()) {
    on<HomeLoadRequested>(_onLoad);
    on<HomeCleared>((event, emit) => emit(const HomeState()));
  }

  final HomeRepository _repository;
  final GetPlafondUseCase? _getPlafondUseCase;

  Future<void> _onLoad(HomeLoadRequested event, Emitter<HomeState> emit) async {
    if (!event.silent) {
      emit(state.copyWith(isLoading: true, errorMessage: null));
    }
    try {
      final data = await _repository.loadHome();

      // Prefer dedicated plafond endpoint (source of truth for solde).
      var remaining = data.plafondRemaining;
      var mensuel = data.plafondMensuel;
      var spent = data.plafondSpent;
      final getPlafond = _getPlafondUseCase;
      if (getPlafond != null) {
        try {
          final plafond = await getPlafond();
          remaining = plafond.remaining ?? remaining;
          mensuel = plafond.plafondMensuel ?? mensuel;
          spent = plafond.spentThisMonth;
          if (kDebugMode) {
            debugPrint(
              '[plafond] mensuel=$mensuel spent=${plafond.spentThisMonth} '
              'remaining=${plafond.remaining}',
            );
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('[plafond] GET /users/me/plafond failed: $e');
          }
        }
      }

      CartService.instance.setPlafond(
        remaining: remaining,
        mensuel: mensuel,
        spent: spent,
        overwrite: true,
      );

      emit(state.copyWith(isLoading: false, errorMessage: null, data: data));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: ApiErrorMapper.fromException(e),
      ));
    }
  }
}
