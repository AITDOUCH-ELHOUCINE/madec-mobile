import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/core/services/cart_service.dart';
import 'package:my_madec/features/home/domain/repositories/home_repository.dart';
import 'package:my_madec/features/home/presentation/bloc/home_event.dart';
import 'package:my_madec/features/home/presentation/bloc/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._repository) : super(const HomeState()) {
    on<HomeLoadRequested>(_onLoad);
  }

  final HomeRepository _repository;

  Future<void> _onLoad(HomeLoadRequested event, Emitter<HomeState> emit) async {
    if (!event.silent) {
      emit(state.copyWith(isLoading: true, errorMessage: null));
    }
    try {
      final data = await _repository.loadHome();
      CartService.instance.setPlafond(
        remaining: data.plafondRemaining,
        mensuel: data.plafondMensuel,
      );
      emit(state.copyWith(isLoading: false, errorMessage: null, data: data));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: ApiErrorMapper.fromException(e)));
    }
  }
}
