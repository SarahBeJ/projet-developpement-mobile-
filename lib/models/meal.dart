class Meal {
  String id;
  String name;
  double kcal;
  double proteins;
  double carbs;
  double fats;

  Meal({
    required this.id,
    required this.name,
    required this.kcal,
    this.proteins = 0,
    this.carbs = 0,
    this.fats = 0,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['_id']?.toString() ?? '',
      name: json['name'] ?? 'Sans nom',
      kcal: (json['kcal'] ?? 0).toDouble(),
      proteins: (json['proteins'] ?? 0).toDouble(),
      carbs: (json['carbs'] ?? 0).toDouble(),
      fats: (json['fats'] ?? 0).toDouble(),
    );
  }
}