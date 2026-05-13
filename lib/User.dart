class User {
  final int id;
  final String name;
  final String city;
  final int age;
  final List<String> hobbies;

  User({
    required this.id,
    required this.name,
    required this.city,
    required this.age,
    required this.hobbies,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      city: json['city'] as String,
      age: json['age'] as int,
      hobbies: List<String>.from(json['hobbies'] as List),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'age': age,
      'hobbies': hobbies,
    };
  }

  User copyWith({
    int? id,
    String? name,
    String? city,
    int? age,
    List<String>? hobbies,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      city: city ?? this.city,
      age: age ?? this.age,
      hobbies: hobbies ?? this.hobbies,
    );
  }
}