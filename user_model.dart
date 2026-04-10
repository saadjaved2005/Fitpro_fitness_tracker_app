class UserModel {
  final String id;
  final String name;
  final String email;
  final double weight;
  final String fitnessGoal;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.weight,
    required this.fitnessGoal,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'weight': weight,
    'fitness_goal': fitnessGoal,
    'created_at': createdAt.toIso8601String(),
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    email: json['email'] ?? '',
    weight: (json['weight'] ?? 0).toDouble(),
    fitnessGoal: json['fitness_goal'] ?? '',
    createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
  );
}