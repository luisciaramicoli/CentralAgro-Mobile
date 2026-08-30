class MessageModel {
  final String role;
  final String content;
  final DateTime createdAt;
  final String? imagePreview;

  MessageModel({
    required this.role,
    required this.content,
    required this.createdAt,
    this.imagePreview,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      role: json['role'],
      content: json['content'],
      createdAt: DateTime.parse(json['created_at']),
      imagePreview: json['image_preview'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'role': role,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'image_preview': imagePreview,
    };
  }
}
