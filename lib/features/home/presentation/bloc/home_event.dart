import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => [];
}

/// Forgets the previous account's home data.
class HomeCleared extends HomeEvent {
  const HomeCleared();
}

class HomeLoadRequested extends HomeEvent {
  const HomeLoadRequested({this.silent = false});

  final bool silent;

  @override
  List<Object?> get props => [silent];
}
