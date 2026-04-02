class Experience {
  final String id;
  final String title;
  final String description;
  final String imageUrl;

  Experience({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
  });

  factory Experience.fromMap(Map<String, dynamic> data, String documentId) {
    return Experience(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
    };
  }
}
