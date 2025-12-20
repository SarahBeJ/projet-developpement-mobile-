import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'meals_screen.dart';
import 'exercises_screen.dart';
import 'bmr_screen.dart';
import 'login_screen.dart';
import 'UserProfileScreen.dart';
import '../theme/app_colors.dart';


class DashboardScreen extends StatefulWidget {
  final ApiService api;
  const DashboardScreen({super.key, required this.api});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PageController _controller = PageController();
  int _index = 0;
  late String role; // <-- on déclare la variable

  @override
  void initState() {
    super.initState();
    role = widget.api.role ?? 'user'; // <-- on récupère le rôle ici
  }

  List<Widget> get _screens => [
    HomeScreen(api: widget.api),
    MealsScreen(api: widget.api, role: role), // rôle transmis correctement
    ExercisesScreen(api: widget.api),
    BmrScreen(),
  ];


  void logout() {
    widget.api.logout(); // <-- déconnecte le token et le rôle
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UserProfileScreen(api: widget.api)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: PageView(
        controller: _controller,
        onPageChanged: (i) => setState(() => _index = i),
        children: _screens,
      ),
      bottomNavigationBar: _bottomBar(),
    );
  }

  Widget _bottomBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) {
          _controller.animateToPage(
            i,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
          setState(() => _index = i);
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textLight,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant), label: 'Repas'),
          BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'Sport'),
          BottomNavigationBarItem(icon: Icon(Icons.calculate), label: 'BMR'),
        ],
      ),
    );
  }
}

/* ------------------------------- HOME SCREEN ------------------------------ */

class HomeScreen extends StatelessWidget {
  final ApiService api;
  const HomeScreen({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        _appBar(context),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _welcomeCard(),
              const SizedBox(height: 24),
              _quickActions(),
              const SizedBox(height: 24),
              _statsCard(),
            ]),
          ),
        ),
      ],
    );
  }

  SliverAppBar _appBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.primary,
      expandedHeight: 120,
      flexibleSpace: FlexibleSpaceBar(
        title: const Text(
          'SPORT NUTRITION',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, Color(0xFF4FACFE)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.person),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => UserProfileScreen(api: api)),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
          ),
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _welcomeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFF4FACFE)]),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 6))],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bienvenue 👋', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 6),
          Text('Suivez votre nutrition, vos entraînements et vos performances', style: TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _quickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _actionCard(Icons.restaurant, 'Repas', AppColors.secondary),
        _actionCard(Icons.fitness_center, 'Exercices', AppColors.primary),
        _actionCard(Icons.calculate, 'BMR', AppColors.accent),
      ],
    );
  }

  Widget _actionCard(IconData icon, String label, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _statsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('Statistiques du jour', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(height: 12),
          _StatRow(label: 'Calories consommées', value: '1850 kcal'),
          _StatRow(label: 'Exercices effectués', value: '3'),
          _StatRow(label: 'Objectif atteint', value: '78%'),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textLight)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
