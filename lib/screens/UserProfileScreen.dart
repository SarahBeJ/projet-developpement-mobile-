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
    setState(() => loading = true);
    try {
      final data = await widget.api.getUserProfile();
      print("Données reçues du serveur: $data"); // Regarde tes logs ici !

      if (data != null) {
        // Si ton serveur renvoie { "user": { ... } } utilise data['user']
        // Si ton serveur renvoie directement { ... } utilise data
        final userData = data.containsKey('user') ? data['user'] : data;

        setState(() {
          nameController.text = (userData['name'] ?? '').toString();
          emailController.text = (userData['email'] ?? '').toString();
          heightController.text = (userData['height'] ?? '').toString();
          weightController.text = (userData['weight'] ?? '').toString();
          ageController.text = (userData['age'] ?? '').toString();
          sex = userData['sex'] ?? 'male';
        });
      }
    } catch (e) {
      print("Erreur chargement profil: $e");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _saveProfile() async {
    setState(() {
      loading = true;
      message = null;
    });

    // On appelle la méthode qui est DANS l'ApiService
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
      message = success ? "Profil mis à jour avec succès !" : "Erreur lors de la mise à jour";
    });

    if (success) {
      // Optionnel : cacher le message après 3 secondes
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => message = null);
      });
    }
  }

  void _logout() {
    widget.api.logout();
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('MON PROFIL', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: loading && nameController.text.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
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
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: loading ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('ENREGISTRER LES MODIFICATIONS',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),

            if (message != null) _buildMessageBanner(),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBanner() {
    bool isSuccess = message!.contains("succès");
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSuccess ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isSuccess ? Colors.green : Colors.red),
      ),
      child: Row(
        children: [
          Icon(isSuccess ? Icons.check_circle : Icons.error, color: isSuccess ? Colors.green : Colors.red),
          const SizedBox(width: 10),
          Expanded(child: Text(message!, style: TextStyle(color: isSuccess ? Colors.green : Colors.red))),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon,
      {TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildSexField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Sexe', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
        Row(
          children: [
            Expanded(
              child: RadioListTile<String>(
                title: const Text('Homme'),
                value: 'male',
                groupValue: sex,
                onChanged: (v) => setState(() => sex = v!),
              ),
            ),
            Expanded(
              child: RadioListTile<String>(
                title: const Text('Femme'),
                value: 'female',
                groupValue: sex,
                onChanged: (v) => setState(() => sex = v!),
              ),
            ),
          ],
        ),
      ],
    );
  }
}