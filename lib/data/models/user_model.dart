class UserModel {
  final int? id;
  final String? nome;
  final String? email;
  final String? role;
  final String? avatar;
  final Map<String, dynamic>? metadata;

  UserModel({
    this.id,
    this.nome,
    this.email,
    this.role,
    this.avatar,
    this.metadata,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: int.tryParse((json['id'] ?? json['usuarioID'])?.toString() ?? '0'),
      nome: json['nome'],
      email: json['email'],
      role: json['role'],
      avatar: json['avatar'],
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'role': role,
      'avatar': avatar,
      'metadata': metadata,
    };
  }
}
