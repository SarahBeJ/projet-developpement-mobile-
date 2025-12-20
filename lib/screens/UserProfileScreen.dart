import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import 'login_screen.dart';

class UserProfileScreen extends StatefulWidget {
  final ApiService api;
  const UserProfileScreen({Key? key, required this.api}) : super(key: key);

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController ageController = TextEditingController();

  String sex = 'male';
  bool loading = false;
  String? message;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await widget.api.getUserProfile();
    if (user != null) {
      setState(() {
        nameController.text = user['name'] ?? '';
        emailController.text = user['email'] ?? '';
        heightController.text = user['height']?.toString() ?? '';
        weightController.text = user['weight']?.toString() ?? '';
        ageController.text = user['age']?.toString() ?? '';
        sex = user['sex'] ?? 'male';
      });
    }
  }

  Future<void> _saveProfile() async {
    setState(() => loading = true);
    final success = await widget.api.updateUserProfile(
      nameController.text.trim(),
      emailController.text.trim(),
      heightController.text.trim(),
      weightController.text.trim(),
      ageController.text.trim(),
      sex,
    );
    setState(() {
      loading = false;
      message = success ? "Profil mis à jour avec succès" : "Erreur lors de la mise à jour";
    });
  }

  void _logout() {
    widget.api.logout(); // supprime le token côté API/service
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    heightController.dispose();
    weightController.dispose();
    ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Déconnexion',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildTextField(nameController, 'Nom complet', Icons.person),
            const SizedBox(height: 16),
            _buildTextField(emailController, 'Email', Icons.email),
            const SizedBox(height: 16),
            _buildTextField(heightController, 'Taille (cm)', Icons.height, keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            _buildTextField(weightController, 'Poids (kg)', Icons.monitor_weight, keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            _buildTextField(ageController, 'Âge', Icons.calendar_today, keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            _buildSexField(),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: loading ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: loading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                    : const Text(
                  'ENREGISTRER',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                ),
              ),
            ),
            if (message != null)
              Container(
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.secondary),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.secondary),
                    const SizedBox(width: 8),
                    Expanded(child: Text(message!, style: const TextStyle(color: AppColors.textDark))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon,
      {TextInputType keyboardType = TextInputType.text}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AppColors.primary),
          prefixIcon: Icon(icon, color: AppColors.primary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildSexField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Sexe',
              style: TextStyle(color: AppColors.primary, fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  value: 'male',
                  groupValue: sex,
                  onChanged: (val) => setState(() => sex = val!),
                  title: const Text('Homme'),
                  dense: true,
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  value: 'female',
                  groupValue: sex,
                  onChanged: (val) => setState(() => sex = val!),
                  title: const Text('Femme'),
                  dense: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
