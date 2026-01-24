import 'package:flutter/material.dart';
import '../theme/app_colors.dart'; // Import de tes couleurs globales

class BmrScreen extends StatefulWidget {
  const BmrScreen({super.key});

  @override
  _BmrScreenState createState() => _BmrScreenState();
}

class _BmrScreenState extends State<BmrScreen> {
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  String sex = 'male';
  double? bmr;

  void calculateBMR() {
    final w = double.tryParse(weightController.text) ?? 0;
    final h = double.tryParse(heightController.text) ?? 0;
    final a = double.tryParse(ageController.text) ?? 0;

    if (w == 0 || h == 0 || a == 0) return;

    setState(() {
      // Utilisation de la formule de Harris-Benedict
      if (sex == 'male') {
        bmr = 88.36 + (13.4 * w) + (4.8 * h) - (5.7 * a);
      } else {
        bmr = 447.6 + (9.2 * w) + (3.1 * h) - (4.3 * a);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Suppression du Scaffold ici car il est déjà dans le Dashboard
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 10),
          const Text(
            'Calculer votre métabolisme de base (BMR)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 25),
          _buildInputField('Poids (kg)', weightController, Icons.fitness_center),
          const SizedBox(height: 16),
          _buildInputField('Taille (cm)', heightController, Icons.height),
          const SizedBox(height: 16),
          _buildInputField('Âge', ageController, Icons.cake),
          const SizedBox(height: 20),
          _buildSexSelector(),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: calculateBMR,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
            ),
            child: const Text('CALCULER', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 30),
          if (bmr != null) _resultCard(),
        ],
      ),
    );
  }

  Widget _resultCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.primary, Colors.blue.shade300]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          const Text('Votre BMR estimé', style: TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 8),
          Text(
            '${bmr!.toStringAsFixed(0)} kcal/jour',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          const Text(
            'C\'est l\'énergie que votre corps brûle au repos total.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 12, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: AppColors.primary),
          border: InputBorder.none,
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildSexSelector() {
    return Row(
      children: [
        Expanded(child: _sexButton('Homme', 'male')),
        const SizedBox(width: 15),
        Expanded(child: _sexButton('Femme', 'female')),
      ],
    );
  }

  Widget _sexButton(String label, String value) {
    final isSelected = sex == value;
    return GestureDetector(
      onTap: () => setState(() => sex = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.primary),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}