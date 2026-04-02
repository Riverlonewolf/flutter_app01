class Profile {
  final String name;
  final String headline;
  final String bio;
  final String email;
  final String profileImageUrl;
  final String githubUrl;

  Profile({
    required this.name,
    required this.headline,
    required this.bio,
    required this.email,
    required this.profileImageUrl,
    required this.githubUrl,
  });

  factory Profile.fromMap(Map<String, dynamic> data) {
    return Profile(
      name: data['name'] ?? 'Your Name',
      headline: data['headline'] ?? 'Your Headline / Job Title',
      bio: data['bio'] ?? 'Write a short bio about yourself here.',
      email: data['email'] ?? '',
      profileImageUrl: data['profileImageUrl'] ?? '',
      githubUrl: data['githubUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'headline': headline,
      'bio': bio,
      'email': email,
      'profileImageUrl': profileImageUrl,
      'githubUrl': githubUrl,
    };
  }
}
