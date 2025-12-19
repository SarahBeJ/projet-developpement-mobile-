import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/meal.dart';
import '../models/exercise.dart';

class ApiService {
  final String baseUrl = 'http://10.0.2.2:4000/api'; // émulateur Android

  String? token;

  Map<String, String> get headers {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token'
    };
  }

  // Auth
  Future<User?> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      token = data['token'];
      return User.fromJson(data['user']);
    }
    return null;
  }

  Future<User?> signup(
      String name,
      String email,
      String password,
      String height,
      String weight,
      String age,
      String sex, // 'male' ou 'female'
      ) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/signup'),
      headers: headers,
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'height': height,
        'weight': weight,
        'age': age,
        'sex': sex,
      }),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      token = data['token'];
      return User.fromJson(data['user']);
    }
    return null;
  }



  // Meals
  Future<List<Meal>> getMeals() async {
    final res = await http.get(Uri.parse('$baseUrl/meals'), headers: headers);
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      return list.map((e) => Meal.fromJson(e)).toList();
    }
    return [];
  }

  Future<Meal?> addMeal(Meal meal) async {
    final res = await http.post(
      Uri.parse('$baseUrl/meals'),
      headers: headers,
      body: jsonEncode(meal.toJson()),
    );
    if (res.statusCode == 200) {
      return Meal.fromJson(jsonDecode(res.body));
    }
    return null;
  }

  // AJOUTER CETTE MÉTHODE MANQUANTE
  Future<bool> deleteMeal(String mealId) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/meals/$mealId'),
      headers: headers,
    );
    return res.statusCode == 200; // Retourne true si suppression réussie
  }

  // Exercises
  Future<List<Exercise>> getExercises() async {
    final res = await http.get(Uri.parse('$baseUrl/exercises'), headers: headers);
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      return list.map((e) => Exercise.fromJson(e)).toList();
    }
    return [];
  }

  Future<Exercise?> addExercise(Exercise exercise) async {
    final res = await http.post(
      Uri.parse('$baseUrl/exercises'),
      headers: headers,
      body: jsonEncode(exercise.toJson()),
    );
    if (res.statusCode == 200) {
      return Exercise.fromJson(jsonDecode(res.body));
    }
    return null;
  }
}