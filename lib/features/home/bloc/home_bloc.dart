import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/home_service.dart';
import 'home_event.dart';
import 'home_state.dart';
import '../../../core/models/audio_model.dart';


class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeService _homeService = HomeService();

  HomeBloc() : super(HomeInitial()) {
    on<HomeRecentRequested>(_onHomeRecentRequested);
  }

  Future<void> _onHomeRecentRequested(
    HomeRecentRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeLoading());
    try {
      final items = await _homeService.getRecentItems();
      emit(HomeLoaded(
        recentAudios: items['audios'] as List<AudioModel>,
      ));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
