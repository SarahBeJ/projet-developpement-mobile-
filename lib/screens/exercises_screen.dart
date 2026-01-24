import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/exercise.dart';

class ExercisesScreen extends StatefulWidget {
  final ApiService api;
  final String role; // Ajout du rôle ici

  const ExercisesScreen({super.key, required this.api, required this.role});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  List<Exercise> exercises = [];
  bool loading = true;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _musclesCtrl = TextEditingController();
  final TextEditingController _durationCtrl = TextEditingController();
  final TextEditingController _caloriesCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    fetchExercises();
  }

  Future<void> fetchExercises() async {
    setState(() => loading = true);
    try {
      final list = await widget.api.getExercises();
      setState(() {
        exercises = list;
      });
    } catch (e) {
      _showSnackBar('Erreur lors de la récupération', Colors.red);
    } finally {
      setState(() => loading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  List<String> _parseMuscles(String input) {
    return input.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  }

  Future<void> _deleteExercise(String? id) async {
    if (id == null) return;

    // Ajout d'une confirmation de suppression pour le coach
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cet exercice ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('ANNULER')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('SUPPRIMER', style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (confirm) {
      // await widget.api.deleteExercise(id); // Décommenter si la méthode existe
      setState(() {
        exercises.removeWhere((element) => element.id == id);
      });
      _showSnackBar('Exercice supprimé', Colors.orange);
    }
  }

  Future<void> _showAddExerciseSheet() async {
    _nameCtrl.clear();
    _musclesCtrl.clear();
    _durationCtrl.clear();
    _caloriesCtrl.clear();
    _submitting = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
                  const SizedBox(height: 20),
                  const Text('AJOUTER UN EXERCICE', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A2980))),
                  const SizedBox(height: 20),
                  _buildInput(_nameCtrl, 'Nom', Icons.fitness_center),
                  const SizedBox(height: 12),
                  _buildInput(_musclesCtrl, 'Muscles', Icons.accessibility_new),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildInput(_durationCtrl, 'Min', Icons.timer, isNumber: true)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildInput(_caloriesCtrl, 'Kcal', Icons.local_fire_department, isNumber: true)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submitNewExercise,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A2980),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: _submitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('ENREGISTRER', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController ctrl, String label, IconData icon, {bool isNumber = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF1A2980)),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
      validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
    );
  }

  Future<void> _submitNewExercise() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final newEx = Exercise(
        id: null,
        name: _nameCtrl.text.trim(),
        muscles: _parseMuscles(_musclesCtrl.text),
        durationMin: int.parse(_durationCtrl.text.trim()),
        caloriesBurned: double.parse(_caloriesCtrl.text.trim()),
      );
      final created = await widget.api.addExercise(newEx);
      if (created != null) {
        setState(() => exercises.insert(0, created));
        Navigator.pop(context);
        _showSnackBar('Exercice ajouté !', Colors.green);
      }
    } catch (e) {
      _showSnackBar('Erreur lors de l\'ajout', Colors.red);
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('MES EXERCICES', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF1A2980),
        centerTitle: true,
        elevation: 0,
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,

      // --- CONDITION BOUTON AJOUT ---
      floatingActionButton: widget.role == 'coach'
          ? FloatingActionButton(
        backgroundColor: const Color(0xFF1A2980),
        onPressed: _showAddExerciseSheet,
        child: const Icon(Icons.add, color: Colors.white),
      )
          : null,

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : exercises.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
        onRefresh: fetchExercises,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: exercises.length,
          itemBuilder: (context, index) => _buildExerciseCard(exercises[index]),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, size: 70, color: Colors.grey),
          SizedBox(height: 10),
          Text('Aucun exercice disponible.', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(Exercise ex) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF1A2980).withOpacity(0.1),
          child: Icon(_getIcon(ex.name), color: const Color(0xFF1A2980)),
        ),
        title: Text(ex.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${ex.durationMin} min • ${ex.caloriesBurned.round()} kcal'),

        // --- CONDITION BOUTON SUPPRIMER ---
        trailing: widget.role == 'coach'
            ? IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          onPressed: () => _deleteExercise(ex.id),
        )
            : const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      ),
    );
  }

  IconData _getIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('pompe') || n.contains('bras') || n.contains('push')) return Icons.fitness_center;
    if (n.contains('jambe') || n.contains('squat') || n.contains('run')) return Icons.directions_run;
    if (n.contains('abdo')) return Icons.accessibility_new;
    return Icons.sports_gymnastics;
  }
}