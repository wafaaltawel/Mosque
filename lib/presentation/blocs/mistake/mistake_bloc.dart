import 'package:flutter_bloc/flutter_bloc.dart';
import 'mistake_event.dart';
import 'mistake_state.dart';
import 'package:quran/data/repositories/mistake_repository.dart';

class MistakeBloc extends Bloc<MistakeEvent, MistakeState> {
  final MistakeRepository repository;

  MistakeBloc(this.repository) : super(MistakeInitial()) {
    on<LoadMistakes>((event, emit) async {
      emit(MistakeLoading());
      try {
        final mistakes = await repository.fetchMistakes();
        emit(MistakeLoaded(mistakes));
      } catch (e) {
        emit(MistakeError(e.toString()));
      }
    });
  }
}
