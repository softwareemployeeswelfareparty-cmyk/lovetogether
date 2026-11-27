class ProfileModel {
  final String id;
  final String email;
  final String displayName;
  final String handle;
  final String? avatarUrl;
  final DateTime createdAt;

  ProfileModel({
    required this.id,
    required this.email,
    required this.displayName,
    required this.handle,
    this.avatarUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'display_name': displayName,
    'handle': handle,
    'avatar_url': avatarUrl,
    'created_at': createdAt.toIso8601String(),
  };

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
    id: json['id'] as String,
    email: json['email'] as String? ?? '',
    displayName: json['display_name'] as String? ?? 'User',
    handle: json['handle'] as String? ?? '@user',
    avatarUrl: json['avatar_url'] as String?,
    createdAt: json['created_at'] != null 
        ? DateTime.parse(json['created_at'] as String) 
        : DateTime.now(),
  );

  ProfileModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? handle,
    String? avatarUrl,
    DateTime? createdAt,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      handle: handle ?? this.handle,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
