import 'package:quran/data/models/mistake_model.dart';

abstract class MistakeState {}

class MistakeInitial extends MistakeState {}

class MistakeLoading extends MistakeState {}

class MistakeLoaded extends MistakeState {
  final List<Mistake> mistakes;
  MistakeLoaded(this.mistakes);
}

class MistakeError extends MistakeState {
  final String message;
  MistakeError(this.message);
}
