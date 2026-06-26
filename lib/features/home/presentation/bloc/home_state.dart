import 'package:equatable/equatable.dart';
import 'package:my_madec/features/home/domain/repositories/home_repository.dart';

class HomeState extends Equatable {
  const HomeState({
    this.isLoading = false,
    this.errorMessage,
    this.data,
  });

  final bool isLoading;
  final String? errorMessage;
  final HomeData? data;

  HomeState copyWith({
    bool? isLoading,
    String? errorMessage,
    HomeData? data,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      data: data ?? this.data,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, data];
}
