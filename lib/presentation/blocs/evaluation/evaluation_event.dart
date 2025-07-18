abstract class EvaluationEvent {}

class LoadEvaluations extends EvaluationEvent {
  final int campaignId;
  LoadEvaluations(this.campaignId);
}
