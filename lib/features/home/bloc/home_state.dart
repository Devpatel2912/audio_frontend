import 'package:equatable/equatable.dart';
import '../../../core/models/audio_model.dart';


abstract class HomeState extends Equatable {
  const HomeState();
  
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<AudioModel> recentAudios;

  const HomeLoaded({
    required this.recentAudios,
  });

  @override
  List<Object?> get props => [recentAudios];
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}
