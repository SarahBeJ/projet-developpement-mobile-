import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/exercise.dart';

class ExercisesScreen extends StatefulWidget {
  final ApiService api;
  ExercisesScreen({required this.api});

  @override
  _ExercisesScreenState createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  List<Exercise> exercises = [];
  bool loading = true;

  // Form controllers pour l'ajout
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _musclesCtrl = TextEditingController(); // "Abdos, Jambes"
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la récupération des exercices')),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  List<String> _parseMuscles(String input) {
    return input
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();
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
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, controller) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).viewInsets.bottom + 16),
          child: SingleChildScrollView(
            controller: controller,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 60,
                    height: 6,
                    margin: EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(6)),
                  ),
                ),
                Text('Ajouter un exercice', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 12),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: InputDecoration(labelText: 'Nom', border: OutlineInputBorder()),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Nom requis' : null,
                      ),
                      SizedBox(height: 12),
                      TextFormField(
                        controller: _musclesCtrl,
                        decoration: InputDecoration(
                          labelText: 'Muscles (séparés par des virgules)',
                          hintText: 'Ex: Abdos, Jambes',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Au moins un muscle' : null,
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _durationCtrl,
                              decoration: InputDecoration(labelText: 'Durée (min)', border: OutlineInputBorder()),
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Durée requise';
                                final n = int.tryParse(v.trim());
                                if (n == null || n <= 0) return 'Durée invalide';
                                return null;
                              },
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _caloriesCtrl,
                              decoration: InputDecoration(labelText: 'Calories', border: OutlineInputBorder()),
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Calories requises';
                                final d = double.tryParse(v.trim());
                                if (d == null || d < 0) return 'Valeur invalide';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submitting ? null : _submitNewExercise,
                          child: _submitting
                              ? SizedBox(height: 16, width: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : Text('Ajouter'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF1A2980),
                            padding: EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitNewExercise() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameCtrl.text.trim();
    final muscles = _parseMuscles(_musclesCtrl.text);
    final duration = int.parse(_durationCtrl.text.trim());
    final calories = double.parse(_caloriesCtrl.text.trim());

    setState(() => _submitting = true);

    try {
      // Construire l'objet Exercise (sans id)
      final newExercise = Exercise(
        id: null,
        name: name,
        muscles: muscles,
        durationMin: duration,
        caloriesBurned: calories,
      );

      // Appel API: utilise addExercise (correspond à ton ApiService)
      final created = await widget.api.addExercise(newExercise);

      if (created != null) {
        setState(() {
          exercises.insert(0, created); // ajouter en tête
        });

        Navigator.of(context).pop(); // fermer le bottom sheet
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Exercice ajouté')));
      } else {
        // échec (API n'a pas renvoyé d'objet)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Échec ajout : réponse API invalide')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur lors de l\'ajout')));
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _musclesCtrl.dispose();
    _durationCtrl.dispose();
    _caloriesCtrl.dispose();
    super.dispose();
  }

  // UI principale
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('MES EXERCICES', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2)),
        backgroundColor: Color(0xFF1A2980),
        elevation: 0,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xFF1A2980),
        onPressed: _showAddExerciseSheet,
        child: Icon(Icons.add),
      ),
      body: loading
          ? _buildLoading()
          : exercises.isEmpty
          ? _buildEmpty()
          : Container(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${exercises.length} exercice${exercises.length > 1 ? 's' : ''} disponible${exercises.length > 1 ? 's' : ''}',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 16),
            Expanded(
              child: RefreshIndicator(
                onRefresh: fetchExercises,
                child: ListView.builder(
                  itemCount: exercises.length,
                  itemBuilder: (context, index) {
                    final exercise = exercises[index];
                    return _buildExerciseCard(exercise, index);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A2980))),
        SizedBox(height: 16),
        Text('Chargement des exercices...', style: TextStyle(color: Color(0xFF1A2980), fontSize: 16)),
      ]),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.fitness_center, size: 80, color: Colors.grey.shade400),
        SizedBox(height: 16),
        Text('Aucun exercice disponible', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
      ]),
    );
  }

  Widget _buildExerciseCard(Exercise exercise, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [
              _getCardColor(index).withOpacity(0.9),
              _getCardColor(index).withOpacity(0.7),
            ]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.all(16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
              child: Icon(_getExerciseIcon(exercise.name), color: Colors.white, size: 24),
            ),
            title: Text(exercise.name, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(height: 4),
              Row(children: [
                Icon(Icons.timer, color: Colors.white70, size: 16),
                SizedBox(width: 4),
                Text('${exercise.durationMin} min', style: TextStyle(color: Colors.white70)),
              ]),
              SizedBox(height: 2),
              Row(children: [
                Icon(Icons.local_fire_department, color: Colors.white70, size: 16),
                SizedBox(width: 4),
                Text('${exercise.caloriesBurned} kcal brûlées', style: TextStyle(color: Colors.white70)),
              ]),
            ]),
            trailing: Container(padding: EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle), child: Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16)),
          ),
        ),
      ),
    );
  }

  Color _getCardColor(int index) {
    List<Color> colors = [Color(0xFF1A2980), Color(0xFF26D0CE), Color(0xFFFF6B6B), Color(0xFF4ECDC4), Color(0xFF45B7D1)];
    return colors[index % colors.length];
  }

  IconData _getExerciseIcon(String exerciseName) {
    final name = exerciseName.toLowerCase();
    if (name.contains('abdo')) return Icons.accessibility_new;
    if (name.contains('jambe') || name.contains('leg') || name.contains('squat') || name.contains('fente')) return Icons.directions_run;
    if (name.contains('bras') || name.contains('pompe') || name.contains('push')) return Icons.fitness_center;
    if (name.contains('cardio') || name.contains('course') || name.contains('burpee')) return Icons.directions_bike;
    return Icons.sports;
  }
}
