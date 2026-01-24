import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'add_meal_screen.dart';
import '../theme/app_colors.dart';
import '../models/meal.dart';

class MealsScreen extends StatefulWidget {
  final ApiService api;
  final String role;

  const MealsScreen({required this.api, required this.role, super.key});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  List<Meal> meals = [];
  bool loading = true;
  double totalKcal = 0;
  double totalProteins = 0;
  double totalCarbs = 0;
  double totalFats = 0;

  @override
  void initState() {
    super.initState();
    fetchMeals();
  }

  void fetchMeals() async {
    final list = await widget.api.getMeals();
    setState(() {
      meals = list;
      totalKcal = 0;
      totalProteins = 0;
      totalCarbs = 0;
      totalFats = 0;

      for (var m in list) {
        totalKcal += m.kcal;
        totalProteins += m.proteins;
        totalCarbs += m.carbs;
        totalFats += m.fats;
      }
      loading = false;
    });
  }

  void _deleteMeal(String mealId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce repas ?'),
        content: const Text('Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ANNULER'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('SUPPRIMER', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      final success = await widget.api.deleteMeal(mealId);
      if (success) {
        fetchMeals();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Repas supprimé avec succès'),
                backgroundColor: AppColors.secondary),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('MES REPAS',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,

      body: Column(
        children: [
          _buildHeaderStats(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('HISTORIQUE DES REPAS',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: AppColors.primary)),
                Text('${meals.length} entrées',
                    style: const TextStyle(color: AppColors.textLight)),
              ],
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : meals.isEmpty
                ? const Center(child: Text('Aucun repas enregistré'))
                : ListView.builder(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 80),
              itemCount: meals.length,
              itemBuilder: (context, index) =>
                  _buildMealCard(meals[index]),
            ),
          ),
        ],
      ),

      // --- LOGIQUE CONDITIONNELLE POUR LE BOUTON D'AJOUT ---
      floatingActionButton: widget.role == 'coach'
          ? FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => AddMealScreen(
                    api: widget.api, onAdded: fetchMeals))),
        child: const Icon(Icons.add, color: Colors.white),
      )
          : null, // Si pas coach, on ne renvoie rien (le bouton disparaît)
    );
  }

  Widget _buildHeaderStats() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
      ),
      child: Column(
        children: [
          const Text('Total aujourd’hui',
              style: TextStyle(color: Colors.white70)),
          Text('${totalKcal.round()} kcal',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _macroSmallInfo('Prot.', totalProteins, Colors.orangeAccent),
              _macroSmallInfo('Gluc.', totalCarbs, Colors.lightBlueAccent),
              _macroSmallInfo('Lip.', totalFats, Colors.pinkAccent),
            ],
          ),
          const SizedBox(height: 15),
          LinearProgressIndicator(
            value: totalKcal > 0 ? totalKcal / 2000 : 0,
            backgroundColor: Colors.white12,
            valueColor: const AlwaysStoppedAnimation(AppColors.accent),
            minHeight: 8,
          ),
        ],
      ),
    );
  }

  Widget _macroSmallInfo(String label, double value, Color color) {
    return Column(
      children: [
        Text('${value.round()}g',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        Text(label,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildMealCard(Meal meal) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle),
              child: Icon(_getMealIcon(meal.name), color: AppColors.primary),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meal.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 5,
                    children: [
                      _macroBadge('${meal.kcal.round()} kcal', AppColors.accent),
                      _macroBadge('P: ${meal.proteins.round()}g', Colors.orange),
                      _macroBadge('G: ${meal.carbs.round()}g', Colors.blue),
                    ],
                  ),
                ],
              ),
            ),
            // On peut aussi restreindre la suppression au coach ici
            if (widget.role == 'coach')
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                onPressed: () => _deleteMeal(meal.id),
              ),
          ],
        ),
      ),
    );
  }

  Widget _macroBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(5)),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  IconData _getMealIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('poulet') || n.contains('viande')) return Icons.restaurant;
    if (n.contains('œuf') || n.contains('petit')) return Icons.breakfast_dining;
    if (n.contains('salade')) return Icons.eco;
    return Icons.lunch_dining;
  }
}