import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/meal.dart';
import '../models/exercise.dart';

class ApiService {
  // Vérifie bien que ton serveur Node tourne sur le port 4000
  final String baseUrl = 'http://10.0.2.2:4000/api';

  String? token;
  String? role;
  String? userId;

  // Headers partagés (inclut le Token si disponible)
  Map<String, String> get headers {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // --- Authentification ---

  Future<User?> login(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: headers,
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        // Extraction des données
        token = data['token'];
        role = data['user']['role'] ?? 'user';
        userId = data['user']['id'] ?? data['user']['_id'];

        // --- LE CONSOLE LOG POUR TESTER ---
        print('DEBUG LOGIN: Token récupéré !');
        print('DEBUG LOGIN: Rôle de l\'utilisateur connecté -> $role');

        return User.fromJson(data['user']);
      } else {
        print('Erreur Login (${res.statusCode}): ${res.body}');
      }
    } catch (e) {
      print('Erreur Critique Login: $e');
    }
    return null;
  }

  Future<User?> signup(
      String name, String email, String password,
      String height, String weight, String age, String sex
      ) async {
    try {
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

      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        token = data['token'];
        role = data['user']['role'] ?? 'user';
        return User.fromJson(data['user']);
      }
    } catch (e) {
      print('Erreur Signup: $e');
    }
    return null;
  }

  Future<List<dynamic>> getEvents() async {
    final res = await http.get(Uri.parse('$baseUrl/events'), headers: headers);
    return res.statusCode == 200 ? jsonDecode(res.body) : [];
  }

  Future<bool> addEvent(String description) async {
    final res = await http.post(
      Uri.parse('$baseUrl/events'),
      headers: headers,
      body: jsonEncode({'description': description}),
    );
    return res.statusCode == 201;
  }
  // --- Gestion des Repas (Meals) ---

  Future<List<Meal>> getMeals() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/meals'), headers: headers);
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List;
        return list.map((e) => Meal.fromJson(e)).toList();
      }
    } catch (e) {
      print('Erreur getMeals: $e');
    }
    return [];
  }

  Future<Meal?> addMeal(Meal meal) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/meals'),
        headers: headers,
        // On explicite le body pour éviter les erreurs de modèle
        body: jsonEncode({
          'name': meal.name,
          'kcal': meal.kcal,
          'proteins': meal.proteins,
          'carbs': meal.carbs,
          'fats': meal.fats,
        }),
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        return Meal.fromJson(jsonDecode(res.body));
      }
    } catch (e) {
      print('Erreur addMeal: $e');
    }
    return null;
  }

  Future<bool> deleteMeal(String mealId) async {
    // Si tu veux que seul le coach supprime :
    if (role != 'coach') {
      print('Action refusée : réservé au coach');
      return false;
    }

    try {
      final res = await http.delete(
        Uri.parse('$baseUrl/meals/$mealId'),
        headers: headers,
      );
      return res.statusCode == 200;
    } catch (e) {
      print('Erreur deleteMeal: $e');
      return false;
    }
  }

  // --- Exercices ---

  Future<List<Exercise>> getExercises() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/exercises'), headers: headers);
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List;
        return list.map((e) => Exercise.fromJson(e)).toList();
      }
    } catch (e) {
      print('Erreur getExercises: $e');
    }
    return [];
  }

  Future<Exercise?> addExercise(Exercise exercise) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/exercises'),
        headers: headers,
        body: jsonEncode(exercise.toJson()),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        return Exercise.fromJson(jsonDecode(res.body));
      }
    } catch (e) {
      print("Erreur addExercise: $e");
    }
    return null;
  }

  // --- Profil ---

  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      print("Appel API vers: $baseUrl/auth/profile avec token: $token");
      final res = await http.get(Uri.parse('$baseUrl/auth/profile'), headers: headers);

      print("Réponse du serveur (${res.statusCode}): ${res.body}");

      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
    } catch (e) {
      print('Erreur réseau getUserProfile: $e');
    }
    return null;
  }

  Future<bool> updateUserProfile(
      String name,
      String email,
      String height,
      String weight,
      String age,
      String sex, {
        String? password,
      }) async {
    try {
      final body = {
        'name': name,
        'email': email,
        'height': height,
        'weight': weight,
        'age': age,
        'sex': sex,
      };
      if (password != null && password.isNotEmpty) body['password'] = password;

      final res = await http.put(
        Uri.parse('$baseUrl/auth/profile'),
        headers: headers,
        body: jsonEncode(body),
      );
      return res.statusCode == 200;
    } catch (e) {
      print("Erreur API UpdateProfile: $e");
      return false;
    }
  }

  void logout() {
    token = null;
    role = null;
  }
}