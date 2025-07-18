class Mistake {
  final int id;
  final int campaignId;
  final String title;
  final int reducedMarks;
  final bool isRelated;

  Mistake({
    required this.id,
    required this.campaignId,
    required this.title,
    required this.reducedMarks,
    required this.isRelated,
  });

  factory Mistake.fromJson(Map<String, dynamic> json) {
    return Mistake(
      id: json['id'],
      campaignId: json['campaign_id'],
      title: json['title'],
      reducedMarks: json['reduced_marks'] ?? 0,
      isRelated: json['is_related'] ?? false,
    );
  }
}
