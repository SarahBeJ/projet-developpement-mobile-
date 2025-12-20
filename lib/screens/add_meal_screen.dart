import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal.dart';
import '../theme/app_colors.dart';

class AddMealScreen extends StatefulWidget {
  final ApiService api;
  final Function() onAdded;
  final String? initialName;
  final double? initialKcal;
  final double? initialProteins;
  final double? initialCarbs;
  final double? initialFats;

  const AddMealScreen({
    super.key,
    required this.api,
    required this.onAdded,
    this.initialName,
    this.initialKcal,
    this.initialProteins,
    this.initialCarbs,
    this.initialFats,
  });

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final kcalController = TextEditingController();
  final proteinsController = TextEditingController();
  final carbsController = TextEditingController();
  final fatsController = TextEditingController();

  String selectedMealType = 'Petit-déjeuner';
  final mealTypes = ['Petit-déjeuner', 'Déjeuner', 'Dîner', 'Collation'];

  bool loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialName != null) nameController.text = widget.initialName!;
    if (widget.initialKcal != null) kcalController.text = widget.initialKcal!.round().toString();
    if (widget.initialProteins != null) proteinsController.text = widget.initialProteins!.round().toString();
    if (widget.initialCarbs != null) carbsController.text = widget.initialCarbs!.round().toString();
    if (widget.initialFats != null) fatsController.text = widget.initialFats!.round().toString();
  }

  void _addMeal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    final meal = Meal(
      id: '',
      name: nameController.text,
      kcal: double.parse(kcalController.text),
      proteins: double.parse(proteinsController.text),
      carbs: double.parse(carbsController.text),
      fats: double.parse(fatsController.text),
    );

    final addedMeal = await widget.api.addMeal(meal);

    if (addedMeal != null) {
      widget.onAdded();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Repas ajouté avec succès'),
          backgroundColor: AppColors.secondary,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de l’ajout'),
          backgroundColor: AppColors.danger,
        ),
      );
    }

  }

  void _calculateCalories() {
    final p = double.tryParse(proteinsController.text) ?? 0;
    final c = double.tryParse(carbsController.text) ?? 0;
    final f = double.tryParse(fatsController.text) ?? 0;
    final kcal = (p * 4) + (c * 4) + (f * 9);
    if (kcal > 0) kcalController.text = kcal.round().toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'AJOUTER UN REPAS',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            /// HEADER
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                ),
              ),
              child: Row(
                children: const [
                  Icon(Icons.restaurant_menu, color: Colors.white, size: 36),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Enregistrez vos repas\net leurs macros-nutriments',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            /// TYPE REPAS
            const Text('Type de repas',
                style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
            const SizedBox(height: 8),

            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: mealTypes.map((type) {
                  final selected = selectedMealType == type;
                  return GestureDetector(
                    onTap: () => setState(() => selectedMealType = type),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.primary),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        type,
                        style: TextStyle(
                          color: selected ? Colors.white : AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            _buildField(
              label: 'Nom du repas',
              controller: nameController,
              icon: Icons.restaurant,
              validator: (v) => v == null || v.isEmpty ? 'Champ requis' : null,
            ),

            const SizedBox(height: 24),

            const Text('Macros-nutriments',
                style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),

            const SizedBox(height: 12),

            Row(children: [
              Expanded(child: _buildMacroField(proteinsController, 'Protéines', AppColors.primary)),
              const SizedBox(width: 12),
              Expanded(child: _buildMacroField(carbsController, 'Glucides', AppColors.secondary)),
              const SizedBox(width: 12),
              Expanded(child: _buildMacroField(fatsController, 'Lipides', AppColors.accent)),
            ]),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: _calculateCalories,
              icon: const Icon(Icons.calculate, color: AppColors.primary),
              label: const Text('Calculer les calories', style: TextStyle(color: AppColors.primary)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 20),

            _buildField(
              label: 'Calories (kcal)',
              controller: kcalController,
              icon: Icons.local_fire_department,
              keyboardType: TextInputType.number,
              validator: (v) => v == null || double.tryParse(v) == null ? 'Nombre invalide' : null,
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: loading ? null : _addMeal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  'AJOUTER LE REPAS',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: AppColors.primary)),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: AppColors.primary),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ]);
  }

  Widget _buildMacroField(TextEditingController c, String label, Color color) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 12)),
      const SizedBox(height: 4),
      TextFormField(
        controller: c,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          prefixIcon: Icon(Icons.circle, color: color, size: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ]);
  }
}
