import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'meals_screen.dart';
import 'exercises_screen.dart';
import 'bmr_screen.dart';
import 'chat_screen.dart'; // Assure-toi d'avoir créé cette page

class DashboardScreen extends StatefulWidget {
  final ApiService api;
  DashboardScreen({required this.api});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  List<Widget> get _screens => [
    _HomeScreen(api: widget.api),
    MealsScreen(api: widget.api),
    ExercisesScreen(api: widget.api),
    BmrScreen(),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  BottomNavigationBar _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) {
        _pageController.animateToPage(index,
            duration: Duration(milliseconds: 350), curve: Curves.easeInOut);
        setState(() => _currentIndex = index);
      },
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: Color(0xFF1A2980),
      unselectedItemColor: Colors.grey,
      selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold),
      items: [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
        BottomNavigationBarItem(icon: Icon(Icons.restaurant), label: 'Repas'),
        BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'Exercices'),
        BottomNavigationBarItem(icon: Icon(Icons.calculate), label: 'BMR'),
      ],
    );
  }
}

/// HOME SCREEN
class _HomeScreen extends StatelessWidget {
  final ApiService api;
  const _HomeScreen({required this.api});

  static final List<Map<String, dynamic>> _sportEvents = [
    {'title': 'Marathon de Paris', 'date': '15 Oct 2024', 'image': '', 'price': 'Gratuit', 'category': 'Course'},
    {'title': 'Tournoi de Tennis', 'date': '22 Nov 2024', 'image': '', 'price': '\$25', 'category': 'Tennis'},
    {'title': 'Yoga en Plein Air', 'date': '5 Dec 2024', 'image': '', 'price': '\$15', 'category': 'Yoga'},
    {'title': 'Compétition Natation', 'date': '12 Jan 2025', 'image': '', 'price': '\$30', 'category': 'Natation'},
  ];

  static final List<Map<String, dynamic>> _gymPackages = [
    {'title': 'Pack Débutant', 'duration': '3 mois', 'price': '\$99', 'features': ['Accès illimité', 'Coach personnel', 'Nutrition']},
    {'title': 'Pack Intermédiaire', 'duration': '6 mois', 'price': '\$179', 'features': ['Accès illimité', 'Coach personnel', 'Nutrition', 'Massages']},
    {'title': 'Pack Expert', 'duration': '1 an', 'price': '\$299', 'features': ['Accès illimité', 'Coach personnel', 'Nutrition', 'Massages', 'Équipement premium']},
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: Color(0xFF1A2980),
            expandedHeight: 120,
            flexibleSpace: FlexibleSpaceBar(
              title: Text('SPORT NUTRITION PRO', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              centerTitle: true,
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1A2980), Color(0xFF26D0CE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(icon: Icon(Icons.notifications), onPressed: () {}),
              IconButton(icon: Icon(Icons.person), onPressed: () {}),
            ],
          ),
          SliverPadding(
            padding: EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                [
                  _buildWelcomeCard(context),
                  SizedBox(height: 24),
                  _HorizontalSection<Map<String, dynamic>>(
                    title: 'ÉVÉNEMENTS SPORTIFS',
                    items: _sportEvents,
                    itemBuilder: _eventCardBuilder,
                    height: 200,
                    seeMore: () {},
                  ),
                  SizedBox(height: 24),
                  _HorizontalSection<Map<String, dynamic>>(
                    title: 'PACKS SALLE DE SPORT',
                    items: _gymPackages,
                    itemBuilder: _packageCardBuilder,
                    height: 220,
                    seeMore: () {},
                  ),
                  SizedBox(height: 24),
                  _buildSpecialOffer(context),
                  SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF1A2980), Color(0xFF26D0CE)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 6))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Bienvenue !', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Text('Découvrez nos événements sportifs et nos offres exclusives', style: TextStyle(color: Colors.white70, fontSize: 14)),
      ]),
    );
  }

  Color _getEventColor(int index) {
    List<Color> colors = [Color(0xFF1A2980), Color(0xFF26D0CE), Color(0xFFFF6B6B), Color(0xFF4ECDC4)];
    return colors[index % colors.length];
  }

  Color _getPackageColor(int index) {
    List<Color> colors = [Color(0xFF1A2980), Color(0xFF26D0CE), Color(0xFFFF6B6B)];
    return colors[index % colors.length];
  }

  Widget _eventCardBuilder(Map<String, dynamic> event, int index) {
    final color = _getEventColor(index);
    return Container(
      width: 280,
      margin: EdgeInsets.only(right: 12),
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
              ),
              child: Center(child: Icon(Icons.sports, color: Colors.white, size: 40)),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event['title'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                  SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                      SizedBox(width: 6),
                      Text(event['date'], style: TextStyle(fontSize: 12, color: Colors.grey))
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                        child: Text(event['category'], style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
                      ),
                      Text(event['price'], style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF6B6B))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _packageCardBuilder(Map<String, dynamic> package, int index) {
    final color = _getPackageColor(index);
    return Container(
      width: 180,
      margin: EdgeInsets.only(right: 12),
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [color.withOpacity(0.95), color.withOpacity(0.75)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(package['title'], style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
              SizedBox(height: 6),
              Text(package['duration'], style: TextStyle(color: Colors.white70, fontSize: 12)),
              SizedBox(height: 8),
              Text(package['price'], style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              SizedBox(height: 10),
              ...package['features'].map<Widget>((f) => Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Row(children: [
                  Icon(Icons.check, color: Colors.white, size: 12),
                  SizedBox(width: 6),
                  Expanded(child: Text(f, style: TextStyle(color: Colors.white, fontSize: 11))),
                ]),
              )),
              Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: color,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('S\'ABONNER', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialOffer(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)])),
      child: Column(
        children: [
          Text('OFFRE SPÉCIALE FIN D\'ANNÉE', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          SizedBox(height: 8),
          Text('-30% sur tous les abonnements\nValable jusqu\'au 31 Décembre', style: TextStyle(color: Colors.white70, fontSize: 14), textAlign: TextAlign.center),
          SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Color(0xFFFF6B6B)),
            child: Text('PROFITER DE L\'OFFRE'),
          ),
        ],
      ),
    );
  }
}

/// Generic horizontal section widget (reusable)
class _HorizontalSection<T> extends StatelessWidget {
  final String title;
  final List<T> items;
  final Widget Function(T item, int index) itemBuilder;
  final double height;
  final VoidCallback? seeMore;

  const _HorizontalSection({required this.title, required this.items, required this.itemBuilder, this.height = 200, this.seeMore});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A2980))),
          TextButton(
            onPressed: seeMore,
            child: Text('VOIR PLUS', style: TextStyle(color: Color(0xFFFF6B6B), fontWeight: FontWeight.bold)),
          ),
        ]),
        SizedBox(
          height: height,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            itemBuilder: (context, index) => itemBuilder(items[index], index),
          ),
        ),
      ],
    );
  }
}
