class Project {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final List<String> techStack;
  final String githubUrl;
  final String liveUrl;

  Project({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.techStack,
    required this.githubUrl,
    required this.liveUrl,
  });

  factory Project.fromMap(Map<String, dynamic> data, String documentId) {
    return Project(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      techStack: List<String>.from(data['techStack'] ?? []),
      githubUrl: data['githubUrl'] ?? '',
      liveUrl: data['liveUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'techStack': techStack,
      'githubUrl': githubUrl,
      'liveUrl': liveUrl,
    };
  }
}
