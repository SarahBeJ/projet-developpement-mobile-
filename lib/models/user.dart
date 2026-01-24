class User {
  final String id;
  final String email;
  final String name;
  final String role;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    try {
      return User(
        // On convertit en String et si c'est null, on met une valeur par défaut
        id: (json['id'] ?? '').toString(),
        email: (json['email'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        role: (json['role'] ?? 'user').toString(),
      );
    } catch (e) {
      print("Erreur lors du parsing JSON: $e");
      // Retourne un utilisateur vide pour éviter le crash de l'app
      return User(id: '', email: '', name: 'Erreur', role: 'user');
    }
  }
}
