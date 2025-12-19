class Exercise {
  String? id;
  String name;
  List<String> muscles;
  int durationMin;
  double caloriesBurned;

  Exercise({this.id, required this.name, required this.muscles, required this.durationMin, required this.caloriesBurned});

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['_id'],
      name: json['name'],
      muscles: List<String>.from(json['muscles'] ?? []),
      durationMin: json['durationMin'] ?? 0,
      caloriesBurned: (json['caloriesBurned'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'muscles': muscles, 'durationMin': durationMin, 'caloriesBurned': caloriesBurned};
  }
}
