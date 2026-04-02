class Skill {
  final String id;
  final String name;
  final String category;
  final int proficiencyLevel;

  Skill({
    required this.id,
    required this.name,
    required this.category,
    required this.proficiencyLevel,
  });

  factory Skill.fromMap(Map<String, dynamic> data, String documentId) {
    return Skill(
      id: documentId,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      proficiencyLevel: data['proficiencyLevel']?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'proficiencyLevel': proficiencyLevel,
    };
  }
}
