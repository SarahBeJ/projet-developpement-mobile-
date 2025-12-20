import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/meal.dart';
import '../models/exercise.dart';

class ApiService {
  final String baseUrl = 'http://10.0.2.2:4000/api'; // émulateur Android

  String? token;
  String? role; // rôle de l'utilisateur connecté

  Map<String, String> get headers {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // --- Déconnexion ---
  void logout() {
    token = null;
    role = null;
  }

  // --- Auth ---
  Future<User?> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: headers,
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      token = data['token'];
      role = data['user']['role'] ?? 'user'; // <- sauvegarde dans ApiService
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
      String sex,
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
      role = data['user']['role']; // récupère le rôle
      return User.fromJson(data['user']);
    }
    return null;
  }

  // --- Meals ---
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

    if (res.statusCode == 200 || res.statusCode == 201) {
      return Meal.fromJson(jsonDecode(res.body));
    } else {
      print('Erreur: ${res.statusCode} - ${res.body}');
    }
    return null;
  }


  Future<bool> deleteMeal(String mealId) async {
    if (role != 'coach') {
      print('Seul le coach peut supprimer un meal');
      return false;
    }

    final res = await http.delete(
      Uri.parse('$baseUrl/meals/$mealId'),
      headers: headers,
    );
    return res.statusCode == 200;
  }

  // --- Exercises ---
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

  // --- Profil utilisateur ---
  Future<Map<String, dynamic>?> getUserProfile() async {
    final res = await http.get(Uri.parse('$baseUrl/auth/profile'), headers: headers);
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    return null;
  }

  Future<bool> updateUserProfile(
      String name,
      String email,
      String height,
      String weight,
      String age,
      String sex,
      {String? password}
      ) async {
    final body = {
      'name': name,
      'email': email,
      'height': height,
      'weight': weight,
      'age': age,
      'sex': sex,
    };
    if (password != null && password.isNotEmpty) {
      body['password'] = password;
    }

    final res = await http.put(
      Uri.parse('$baseUrl/auth/profile'),
      headers: headers,
      body: jsonEncode(body),
    );
    return res.statusCode == 200;
  }
}
