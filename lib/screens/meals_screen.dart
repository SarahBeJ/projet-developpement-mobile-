import 'dart:ffi';

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal.dart';
import 'add_meal_screen.dart';

class MealsScreen extends StatefulWidget {
  final ApiService api;
  MealsScreen({required this.api});

  @override
  _MealsScreenState createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  List<Meal> meals = [];
  bool loading = true;
  double totalCalories = 0;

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
          content: Text('Repas supprimé avec succès'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchMeals();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          'MES REPAS',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Color(0xFF1A2980),
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Header avec total calories
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xFF1A2980),
                  Color(0xFF26D0CE),
                ],
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Total Calories Aujourd\'hui',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  '${totalCalories.round()} kcal',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                LinearProgressIndicator(
                  value: totalCalories / 2000, // Objectif de 2000 kcal
                  backgroundColor: Colors.white.withOpacity(0.3),
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF6B6B)),
                  minHeight: 6,
                ),
                SizedBox(height: 4),
                Text(
                  'Objectif: 2000 kcal',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Suggestions de repas healthy
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'SUGGESTIONS HEALTHY',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A2980),
                      ),
                    ),
                    Icon(Icons.local_fire_department, color: Color(0xFFFF6B6B)),
                  ],
                ),
                SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildHealthyMealSuggestion(
                        'Salade César Light',
                        320,
                        Icons.eco,
                        Colors.green,
                      ),
                      SizedBox(width: 12),
                      _buildHealthyMealSuggestion(
                        'Poulet Grillé & Légumes',
                        450,
                        Icons.restaurant,
                        Color(0xFF26D0CE),
                      ),
                      SizedBox(width: 12),
                      _buildHealthyMealSuggestion(
                        'Smoothie Protéiné',
                        280,
                        Icons.local_drink,
                        Color(0xFFFF6B6B),
                      ),
                      SizedBox(width: 12),
                      _buildHealthyMealSuggestion(
                        'Omelette aux Légumes',
                        350,
                        Icons.breakfast_dining,
                        Colors.orange,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Liste des repas
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'MES REPAS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A2980),
                  ),
                ),
                Text(
                  '${meals.length} repas',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: loading
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A2980)),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Chargement de vos repas...',
                    style: TextStyle(
                      color: Color(0xFF1A2980),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
                : meals.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.restaurant_menu,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Aucun repas enregistré',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Ajoutez votre premier repas !',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: meals.length,
              itemBuilder: (context, index) {
                final meal = meals[index];
                return _buildMealCard(meal, index);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddMealScreen(api: widget.api, onAdded: fetchMeals)),
        ).then((_) => fetchMeals()),
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0xFFFF6B6B).withOpacity(0.4),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Icon(Icons.add, color: Colors.white, size: 30),
        ),
      ),
    );
  }

  Widget _buildHealthyMealSuggestion(String name, int kcal, IconData icon, Color color) {
    return GestureDetector(
      onTap: () {
        // Pré-remplir le formulaire avec cette suggestion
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
        ).then((_) => fetchMeals());
      },
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            SizedBox(height: 8),
            Text(
              name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A2980),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4),
            Text(
              '$kcal kcal',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealCard(Meal meal, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                _getMealColor(index).withOpacity(0.9),
                _getMealColor(index).withOpacity(0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.all(16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getMealIcon(meal.name),
                color: Colors.white,
                size: 24,
              ),
            ),
            title: Text(
              meal.name,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.local_fire_department, color: Colors.white70, size: 16),
                    SizedBox(width: 4),
                    Text(
                      '${meal.kcal} kcal',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

              ],
            ),
            trailing: PopupMenuButton(
              icon: Icon(Icons.more_vert, color: Colors.white),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Supprimer'),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'delete') {
                  _showDeleteDialog(meal);
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(Meal meal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer le repas'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${meal.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteMeal(meal.id);
            },
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Color _getMealColor(int index) {
    List<Color> colors = [
      Color(0xFF4ECDC4),
      Color(0xFF45B7D1),
      Color(0xFF96CEB4),
      Color(0xFFFFEAA7),
      Color(0xFFDDA0DD),
    ];
    return colors[index % colors.length];
  }

  IconData _getMealIcon(String mealName) {
    final name = mealName.toLowerCase();
    if (name.contains('salade') || name.contains('légume')) {
      return Icons.eco;
    } else if (name.contains('poulet') || name.contains('viande')) {
      return Icons.restaurant;
    } else if (name.contains('smoothie') || name.contains('jus')) {
      return Icons.local_drink;
    } else if (name.contains('poisson')) {
      return Icons.set_meal;
    } else if (name.contains('oeuf') || name.contains('omelette')) {
      return Icons.breakfast_dining;
    } else {
      return Icons.restaurant_menu;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}