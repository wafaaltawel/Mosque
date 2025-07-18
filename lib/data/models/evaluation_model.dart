class Evaluation {
  final int id;
  final String title;
  final int points;
  final int minimumMarks;
  final int campaignId;
  final bool isRelated;

  Evaluation({
    required this.id,
    required this.title,
    required this.points,
    required this.minimumMarks,
    required this.campaignId,
    required this.isRelated,
  });

  factory Evaluation.fromJson(Map<String, dynamic> json) {
    return Evaluation(
      id: json['id'],
      title: json['title'],
      points: json['points'],
      minimumMarks: json['minimum_marks'],
      campaignId: json['campaign_id'],
      isRelated: json['is_related'],
    );
  }
}
