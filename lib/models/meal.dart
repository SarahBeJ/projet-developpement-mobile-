class Meal {
  String id; // non-null
  String name;
  double kcal;
  double proteins;
  double carbs;
  double fats;

  Meal({
    required this.id,
    required this.name,
    required this.kcal,
    required this.proteins,
    required this.carbs,
    required this.fats,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['_id']?.toString() ?? '', // <-- converti en String et non-null
      name: json['name'] ?? '',
      kcal: (json['kcal'] ?? 0).toDouble(),
      proteins: (json['proteins'] ?? 0).toDouble(),
      carbs: (json['carbs'] ?? 0).toDouble(),
      fats: (json['fats'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson({bool forApi = true}) {
    final map = {
      'name': name,
      'kcal': kcal,
      'proteins': proteins,
      'carbs': carbs,
      'fats': fats,
    };

    if (!forApi) {
      map['_id'] = id;
    }

    return map;
  }
}
