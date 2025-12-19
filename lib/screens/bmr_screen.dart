import 'package:flutter/material.dart';

class BmrScreen extends StatefulWidget {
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

    if (sex == 'male') {
      bmr = 88.36 + (13.4 * w) + (4.8 * h) - (5.7 * a);
    } else {
      bmr = 447.6 + (9.2 * w) + (3.1 * h) - (4.3 * a);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Calculateur BMR'),
        backgroundColor: Colors.blueAccent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInputField('Poids (kg)', weightController, Icons.fitness_center),
            SizedBox(height: 16),
            _buildInputField('Taille (cm)', heightController, Icons.height),
            SizedBox(height: 16),
            _buildInputField('Âge', ageController, Icons.cake),
            SizedBox(height: 16),
            _buildSexSelector(),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: calculateBMR,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                backgroundColor: Colors.blueAccent,
              ),
              child: Text('Calculer', style: TextStyle(fontSize: 18)),
            ),
            SizedBox(height: 30),
            if (bmr != null)
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Votre BMR: ${bmr!.toStringAsFixed(0)} kcal/jour',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, IconData icon) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            icon: Icon(icon, color: Colors.blueAccent),
            border: InputBorder.none,
            labelText: label,
          ),
        ),
      ),
    );
  }

  Widget _buildSexSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _sexButton('Homme', 'male'),
        SizedBox(width: 20),
        _sexButton('Femme', 'female'),
      ],
    );
  }

  Widget _sexButton(String label, String value) {
    final isSelected = sex == value;
    return GestureDetector(
      onTap: () => setState(() => sex = value),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blueAccent : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blueAccent),
          boxShadow: isSelected
              ? [BoxShadow(color: Colors.blueAccent.withOpacity(0.3), blurRadius: 8, offset: Offset(0, 4))]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.blueAccent,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
