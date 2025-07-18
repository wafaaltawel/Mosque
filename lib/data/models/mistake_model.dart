class Mistake {
  final int id;
  final String title;

  Mistake({required this.id, required this.title});

  factory Mistake.fromJson(Map<String, dynamic> json) {
    return Mistake(id: json['id'], title: json['title']);
  }
}
