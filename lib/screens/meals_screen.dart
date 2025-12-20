import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal.dart';
import 'add_meal_screen.dart';
import '../theme/app_colors.dart';

class MealsScreen extends StatefulWidget {
  final ApiService api;
  final String role; // <-- rôle de l'utilisateur

  const MealsScreen({required this.api, required this.role, super.key});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  List<Meal> meals = [];
  bool loading = true;
  double totalCalories = 0;

  @override
  void initState() {
    super.initState();
    fetchMeals();
  }

  void fetchMeals() async {
    final list = await widget.api.getMeals();
    setState(() {
      meals = list;
      totalCalories = list.fold(0, (sum, meal) => sum + meal.kcal);
      loading = false;
    });
  }

  void _deleteMeal(String mealId) async {
    final success = await widget.api.deleteMeal(mealId);
    if (success) {
      fetchMeals();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Repas supprimé avec succès'),
          backgroundColor: AppColors.secondary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'MES REPAS',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          /// HEADER CALORIES
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.secondary,
                ],
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'Total Calories Aujourd’hui',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${totalCalories.round()} kcal',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: totalCalories / 2000,
                  backgroundColor: Colors.white24,
                  valueColor:
                  const AlwaysStoppedAnimation(AppColors.accent),
                  minHeight: 6,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Objectif : 2000 kcal',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          /// SUGGESTIONS
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'SUGGESTIONS HEALTHY',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                    fontSize: 16,
                  ),
                ),
                Icon(
                  Icons.local_fire_department,
                  color: AppColors.accent,
                ),
              ],
            ),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildHealthyMealSuggestion(
                    'Salade César Light', 320, Icons.eco, AppColors.secondary),
                const SizedBox(width: 12),
                _buildHealthyMealSuggestion(
                    'Poulet & Légumes', 450, Icons.restaurant, AppColors.primary),
                const SizedBox(width: 12),
                _buildHealthyMealSuggestion(
                    'Smoothie Protéiné', 280, Icons.local_drink, AppColors.accent),
              ],
            ),
          ),

          /// TITRE LISTE
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'MES REPAS',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '${meals.length} repas',
                  style: const TextStyle(color: AppColors.textLight),
                ),
              ],
            ),
          ),

          /// LISTE
          Expanded(
            child: loading
                ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            )
                : meals.isEmpty
                ? const Center(
              child: Text(
                'Aucun repas enregistré',
                style: TextStyle(color: AppColors.textLight),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: meals.length,
              itemBuilder: (context, index) {
                return _buildMealCard(meals[index], index);
              },
            ),
          ),
        ],
      ),

      /// FAB uniquement pour les coachs
      floatingActionButton: widget.role == 'coach'
          ? FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddMealScreen(
                api: widget.api,
                onAdded: fetchMeals,
              ),
            ),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      )
          : null,
    );
  }

  /// ---------- WIDGETS ----------

  Widget _buildHealthyMealSuggestion(
      String name, int kcal, IconData icon, Color color) {
    return GestureDetector(
      onTap: widget.role == 'coach'
          ? () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddMealScreen(
              api: widget.api,
              onAdded: fetchMeals,
              initialName: name,
              initialKcal: kcal.toDouble(),
            ),
          ),
        );
      }
          : null,
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            CircleAvatar(
              backgroundColor: color,
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$kcal kcal',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealCard(Meal meal, int index) {
    final color = _mealColors[index % _mealColors.length];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color, color.withOpacity(0.7)],
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: CircleAvatar(
            backgroundColor: Colors.white24,
            child: Icon(_getMealIcon(meal.name), color: Colors.white),
          ),
          title: Text(
            meal.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            '${meal.kcal} kcal',
            style: const TextStyle(color: Colors.white70),
          ),
          trailing: widget.role == 'coach'
              ? IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            onPressed: () => _showDeleteDialog(meal),
          )
              : null,
        ),
      ),
    );
  }

  void _showDeleteDialog(Meal meal) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer le repas'),
        content: Text('Supprimer "${meal.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteMeal(meal.id);
            },
            child: const Text(
              'Supprimer',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  /// ---------- HELPERS ----------

  final List<Color> _mealColors = const [
    AppColors.primary,
    AppColors.secondary,
    AppColors.accent,
  ];

  IconData _getMealIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('salade')) return Icons.eco;
    if (n.contains('poulet') || n.contains('viande')) return Icons.restaurant;
    if (n.contains('smoothie')) return Icons.local_drink;
    if (n.contains('oeuf')) return Icons.breakfast_dining;
    return Icons.restaurant_menu;
  }
}
