import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal.dart';

class AddMealScreen extends StatefulWidget {
  final ApiService api;
  final Function() onAdded;
  final String? initialName;
  final double? initialKcal;
  final double? initialProteins;
  final double? initialCarbs;
  final double? initialFats;

  const AddMealScreen({
    Key? key,
    required this.api,
    required this.onAdded,
    this.initialName,
    this.initialKcal,
    this.initialProteins,
    this.initialCarbs,
    this.initialFats,
  }) : super(key: key);

  @override
  _AddMealScreenState createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  // Clé pour le formulaire de validation
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs pour les champs de texte
  final TextEditingController nameController = TextEditingController();
  final TextEditingController kcalController = TextEditingController();
  final TextEditingController proteinsController = TextEditingController();
  final TextEditingController carbsController = TextEditingController();
  final TextEditingController fatsController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  // Variables d'état
  String? selectedMealType = 'Petit-déjeuner';
  List<String> mealTypes = ['Petit-déjeuner', 'Déjeuner', 'Dîner', 'Collation'];
  bool loading = false;

  @override
  void initState() {
    super.initState();

    // Pré-remplir les champs si des valeurs initiales sont fournies
    if (widget.initialName != null) {
      nameController.text = widget.initialName!;
    }
    if (widget.initialKcal != null) {
      kcalController.text = widget.initialKcal!.round().toString();
    }
    if (widget.initialProteins != null) {
      proteinsController.text = widget.initialProteins!.round().toString();
    }
    if (widget.initialCarbs != null) {
      carbsController.text = widget.initialCarbs!.round().toString();
    }
    if (widget.initialFats != null) {
      fatsController.text = widget.initialFats!.round().toString();
    }
  }

  /// Fonction pour ajouter un nouveau repas
  void _addMeal() async {
    // Validation du formulaire
    if (_formKey.currentState!.validate()) {
      setState(() {
        loading = true;
      });

      // Création de l'objet Meal avec les données du formulaire
      final meal = Meal(
        id: '',
        name: nameController.text,
        kcal: double.parse(kcalController.text),
        proteins: double.parse(proteinsController.text),
        carbs: double.parse(carbsController.text),
        fats: double.parse(fatsController.text),
      );

      // Appel à l'API pour ajouter le repas
      final success = await widget.api.addMeal(meal);
      setState(() {
        loading = false;
      });

      // Gestion de la réponse
      if (success == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Repas ajouté avec succès !'),
            backgroundColor: Colors.green,
          ),
        );
        widget.onAdded(); // Rafraîchir la liste des repas
        Navigator.pop(context); // Retour à l'écran précédent
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de l\'ajout du repas'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Calcule automatiquement les calories basées sur les macros-nutriments
  void _calculateCalories() {
    final proteins = double.tryParse(proteinsController.text) ?? 0;
    final carbs = double.tryParse(carbsController.text) ?? 0;
    final fats = double.tryParse(fatsController.text) ?? 0;

    // Formule de calcul : 1g protéine = 4 kcal, 1g glucide = 4 kcal, 1g lipide = 9 kcal
    final calculatedCalories = (proteins * 4) + (carbs * 4) + (fats * 9);

    // Mise à jour du champ calories si le calcul est valide
    if (calculatedCalories > 0) {
      kcalController.text = calculatedCalories.round().toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          'AJOUTER UN REPAS',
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec informations
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1A2980), Color(0xFF26D0CE)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(Icons.restaurant_menu, color: Colors.white, size: 40),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nouveau Repas',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Enregistrez vos repas avec les macros-nutriments',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 32),

              // Sélection du type de repas
              Text(
                'Type de repas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A2980),
                ),
              ),
              SizedBox(height: 8),
              Container(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: mealTypes.length,
                  itemBuilder: (context, index) {
                    final type = mealTypes[index];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedMealType = type;
                        });
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 8),
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: selectedMealType == type
                              ? Color(0xFFFF6B6B)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: selectedMealType == type
                                ? Color(0xFFFF6B6B)
                                : Colors.grey.shade300,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _getMealTypeIcon(type),
                              color: selectedMealType == type
                                  ? Colors.white
                                  : Color(0xFF1A2980),
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Text(
                              type,
                              style: TextStyle(
                                color: selectedMealType == type
                                    ? Colors.white
                                    : Color(0xFF1A2980),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 24),

              // Champ Nom du repas
              _buildFormField(
                controller: nameController,
                label: 'Nom du repas',
                hintText: 'Ex: Salade César, Poulet Grillé...',
                icon: Icons.restaurant,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un nom pour le repas';
                  }
                  return null;
                },
              ),

              SizedBox(height: 20),

              // Section Macros-nutriments
              Text(
                'MACROS-NUTRIMENTS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A2980),
                ),
              ),
              SizedBox(height: 12),

              // Champs pour les protéines, glucides et lipides
              Row(
                children: [
                  Expanded(
                    child: _buildMacroField(
                      controller: proteinsController,
                      label: 'Protéines (g)',
                      color: Color(0xFFFF6B6B),
                      icon: Icons.fitness_center,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildMacroField(
                      controller: carbsController,
                      label: 'Glucides (g)',
                      color: Color(0xFF4ECDC4),
                      icon: Icons.eco,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildMacroField(
                      controller: fatsController,
                      label: 'Lipides (g)',
                      color: Color(0xFFFFD166),
                      icon: Icons.water_drop,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 12),

              // Bouton pour calcul automatique des calories
              Container(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _calculateCalories,
                  icon: Icon(Icons.calculate, color: Color(0xFF1A2980)),
                  label: Text(
                    'Calculer les calories automatiquement',
                    style: TextStyle(color: Color(0xFF1A2980)),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(color: Color(0xFF1A2980)),
                  ),
                ),
              ),

              SizedBox(height: 20),

              // Champ Calories
              _buildFormField(
                controller: kcalController,
                label: 'Calories (kcal)',
                hintText: 'Ex: 350',
                icon: Icons.local_fire_department,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer le nombre de calories';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Veuillez entrer un nombre valide';
                  }
                  return null;
                },
              ),

              SizedBox(height: 40),

              // Bouton principal d'ajout
              Container(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: loading ? null : _addMeal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFFF6B6B),
                    foregroundColor: Colors.white,
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    shadowColor: Color(0xFFFF6B6B).withOpacity(0.3),
                  ),
                  child: loading
                      ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : Text(
                    'AJOUTER LE REPAS',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20),

              // Section des suggestions rapides
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: Colors.blue),
                        SizedBox(width: 8),
                        Text(
                          'Suggestions Healthy',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A2980),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildQuickSuggestion('Salade Verte', 180, 15, 10, 8),
                        _buildQuickSuggestion('Poulet Grillé', 250, 30, 5, 12),
                        _buildQuickSuggestion('Omelette 2 œufs', 200, 18, 2, 14),
                        _buildQuickSuggestion('Smoothie Vert', 220, 15, 25, 6),
                        _buildQuickSuggestion('Saumon Vapeur', 300, 25, 0, 22),
                        _buildQuickSuggestion('Quinoa Légumes', 280, 12, 40, 8),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Construit un champ de formulaire standard
  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A2980),
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            validator: validator,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: Icon(icon, color: Color(0xFF1A2980)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            style: TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }

  /// Construit un champ spécialisé pour les macros-nutriments
  Widget _buildMacroField({
    required TextEditingController controller,
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A2980),
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '0',
              prefixIcon: Icon(icon, color: color, size: 20),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  /// Construit un bouton de suggestion rapide
  Widget _buildQuickSuggestion(String name, int kcal, int proteins, int carbs, int fats) {
    return GestureDetector(
      onTap: () {
        // Pré-remplir automatiquement tous les champs avec les valeurs de la suggestion
        nameController.text = name;
        kcalController.text = kcal.toString();
        proteinsController.text = proteins.toString();
        carbsController.text = carbs.toString();
        fatsController.text = fats.toString();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.blue.shade200),
        ),
        child: Column(
          children: [
            Text(
              name,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1A2980)),
            ),
            SizedBox(height: 2),
            Text(
              '$kcal kcal',
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
            SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildMiniMacroChip('P', proteins, Color(0xFFFF6B6B)),
                _buildMiniMacroChip('G', carbs, Color(0xFF4ECDC4)),
                _buildMiniMacroChip('L', fats, Color(0xFFFFD166)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Construit un petit indicateur de macro-nutriment
  Widget _buildMiniMacroChip(String label, int value, Color color) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 1),
      child: Text(
        '$label$value',
        style: TextStyle(
          fontSize: 8,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// Retourne l'icône appropriée selon le type de repas
  IconData _getMealTypeIcon(String type) {
    switch (type) {
      case 'Petit-déjeuner':
        return Icons.breakfast_dining;
      case 'Déjeuner':
        return Icons.lunch_dining;
      case 'Dîner':
        return Icons.dinner_dining;
      case 'Collation':
        return Icons.coffee;
      default:
        return Icons.restaurant;
    }
  }
}