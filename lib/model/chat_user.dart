class ChatUser {
  final String id;
  final String displayName;
  final String email;
  final String bio;
  final String avatarUrl;

  ChatUser({
    required this.id,
    required this.displayName,
    required this.email,
    this.bio = '',
    this.avatarUrl = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'displayName': displayName,
      'email': email,
      'bio': bio,
      'avatarUrl': avatarUrl,
    };
  }

  factory ChatUser.fromMap(Map<String, dynamic> map) {
    return ChatUser(
      id: map['id'] ?? '',
      displayName: map['displayName'] ?? '',
      email: map['email'] ?? '',
      bio: map['bio'] ?? '',
      avatarUrl: map['avatarUrl'] ?? '',
    );
  }
}
