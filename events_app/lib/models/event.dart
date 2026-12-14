class Event {
  final int id;
  final String title;
  final String description;
  final String location;
  final DateTime date;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.date,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as int,
      title: json['title'] as String,
      description: (json['description'] ?? '') as String,
      location: json['location'] as String,
      date: DateTime.parse(json['date'] as String),
    );
  }

  /// Body for POST /events (no id — the server assigns it).
  static Map<String, dynamic> toCreateJson({
    required String title,
    required String description,
    required String location,
    required DateTime date,
  }) {
    return {
      'title': title,
      'description': description,
      'location': location,
      'date': date.toIso8601String(),
    };
  }
}
