class EventModel {
  final String id;
  final String title;
  final String category;
  final DateTime date;
  final String description;
  final List<String> imagePaths;
  final List<String> videoPaths;

  EventModel({
    String? id,
    required this.title,
    required this.category,
    required this.date,
    required this.description,
    this.imagePaths = const [],
    this.videoPaths = const [],
  }) : id = id ?? DateTime.now().toIso8601String();

  // Convert EventModel to a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'date': date.toIso8601String(),
      'description': description,
      'imagePaths': imagePaths,
      'videoPaths': videoPaths,
    };
  }

  // Create EventModel from a Map
  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'],
      title: map['title'],
      category: map['category'],
      date: DateTime.parse(map['date']),
      description: map['description'],
      imagePaths: List<String>.from(map['imagePaths'] ?? []),
      videoPaths: List<String>.from(map['videoPaths'] ?? []),
    );
  }
}
