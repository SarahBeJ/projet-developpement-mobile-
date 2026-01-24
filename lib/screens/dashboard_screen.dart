import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../services/api_service.dart';
import 'meals_screen.dart';
import 'exercises_screen.dart';
import 'bmr_screen.dart';
import 'login_screen.dart';
import 'UserProfileScreen.dart';
import 'private_chat_screen.dart';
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
  late IO.Socket socket;
  final FlutterLocalNotificationsPlugin _localNotif = FlutterLocalNotificationsPlugin();

  // Assistant IA MIKA
  bool _isAiOpen = false;
  final List<Map<String, String>> _aiMessages = [];
  final TextEditingController _aiController = TextEditingController();
  final ScrollController _aiScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initNotifications();
    _initGlobalSocket();
  }

  void _initNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _localNotif.initialize(const InitializationSettings(android: androidInit));
  }

  void _initGlobalSocket() {
    // Port 5000 pour Socket.io (Discussion Coach/User)
    socket = IO.io('http://10.0.2.2:5000', IO.OptionBuilder()
        .setTransports(['websocket'])
        .build());

    socket.emit('join', widget.api.userId);

    // ÉCOUTE DES MESSAGES POUR NOTIFICATION
    socket.on('receive_message', (data) {
      _showLocalNotif(
          data['fromName'] ?? "Nouveau message",
          data['message'] ?? ""
      );
    });
  }

  void _showLocalNotif(String title, String body) async {
    const details = AndroidNotificationDetails(
      'chat_channel', 'Messages Chat',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    await _localNotif.show(1, title, body, const NotificationDetails(android: details));
  }

  // LOGIQUE CHAT IA MIKA (Port 8000)
  Future<void> _sendAiMessage(String text) async {
    if (text.trim().isEmpty) return;
    setState(() => _aiMessages.add({"user": text}));
    _aiController.clear();
    try {
      final res = await http.post(Uri.parse("http://10.0.2.2:8000/chat"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"text": text}));
      final data = jsonDecode(res.body);
      setState(() => _aiMessages.add({"bot": data["response"]}));
      _scrollToBottomAi();
    } catch (e) {
      setState(() => _aiMessages.add({"bot": "Mika est hors ligne."}));
    }
  }

  void _scrollToBottomAi() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_aiScrollController.hasClients) {
        _aiScrollController.animateTo(_aiScrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          PageView(
            controller: _controller,
            onPageChanged: (i) => setState(() => _index = i),
            children: [
              HomeScreen(api: widget.api),
              MealsScreen(api: widget.api, role: widget.api.role!),
              ExercisesScreen(api: widget.api, role: widget.api.role!),
              const BmrScreen(),
            ],
          ),
          if (_isAiOpen) _buildAiOverlay(),
        ],
      ),
      bottomNavigationBar: _bottomBar(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => setState(() => _isAiOpen = !_isAiOpen),
        child: Icon(_isAiOpen ? Icons.close : Icons.smart_toy, color: Colors.white),
      ),
    );
  }

  Widget _bottomBar() {
    return BottomNavigationBar(
      currentIndex: _index,
      onTap: (i) { _controller.jumpToPage(i); setState(() => _index = i); },
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
        BottomNavigationBarItem(icon: Icon(Icons.restaurant), label: 'Repas'),
        BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'Sport'),
        BottomNavigationBarItem(icon: Icon(Icons.calculate), label: 'BMR'),
      ],
    );
  }

  Widget _buildAiOverlay() {
    return Positioned(
      bottom: 80, right: 20,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8, height: 400,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 15)]),
        child: Column(children: [
          Container(padding: const EdgeInsets.all(15), decoration: const BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
              child: const Row(children: [Icon(Icons.smart_toy, color: Colors.white), SizedBox(width: 10), Text("MIKA (IA)", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))])),
          Expanded(child: ListView.builder(controller: _aiScrollController, itemCount: _aiMessages.length, itemBuilder: (ctx, i) {
            bool isUser = _aiMessages[i].containsKey("user");
            return Align(alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(margin: const EdgeInsets.all(8), padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: isUser ? Colors.blue[50] : Colors.grey[200], borderRadius: BorderRadius.circular(10)),
                    child: Text(isUser ? _aiMessages[i]["user"]! : _aiMessages[i]["bot"]!)));
          })),
          Padding(padding: const EdgeInsets.all(8.0), child: Row(children: [Expanded(child: TextField(controller: _aiController, decoration: const InputDecoration(hintText: "Question..."))), IconButton(icon: const Icon(Icons.send), onPressed: () => _sendAiMessage(_aiController.text))])),
        ]),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final ApiService api;
  const HomeScreen({super.key, required this.api});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> _events = [];
  bool _loadingEvents = true;
  final TextEditingController _eventCtrl = TextEditingController();

  @override
  void initState() { super.initState(); _fetchEvents(); }

  void _fetchEvents() async {
    final data = await widget.api.getEvents();
    if (mounted) setState(() { _events = data; _loadingEvents = false; });
  }

  @override
  Widget build(BuildContext context) {
    final bool isCoach = widget.api.role == 'coach';
    return CustomScrollView(
      slivers: [
        _appBar(context),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(delegate: SliverChildListDelegate([
            _welcomeCard(),
            const SizedBox(height: 20),
            if (isCoach) _buildCoachInput(),
            const Text("ANNONCES DU COACH", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 16)),
            const SizedBox(height: 12),
            _loadingEvents ? const Center(child: CircularProgressIndicator()) : Column(children: _events.map((e) => _eventCard(e)).toList()),
            const SizedBox(height: 24),
            const Text("ACTIONS RAPIDES", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 12),
            _quickActions(),
          ])),
        ),
      ],
    );
  }

  Widget _buildCoachInput() {
    return Container(margin: const EdgeInsets.only(bottom: 20), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
      child: Row(children: [
        Expanded(child: TextField(controller: _eventCtrl, decoration: const InputDecoration(hintText: "Publier une annonce...", border: InputBorder.none))),
        IconButton(icon: const Icon(Icons.send, color: AppColors.primary), onPressed: () async {
          if(_eventCtrl.text.isEmpty) return;
          await widget.api.addEvent(_eventCtrl.text); _eventCtrl.clear(); _fetchEvents();
        })
      ]),
    );
  }

  Widget _eventCard(dynamic e) {
    return Card(margin: const EdgeInsets.only(bottom: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 2,
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: AppColors.accent, child: Icon(Icons.star, color: Colors.white, size: 20)),
        title: Text(e['description'] ?? ""),
        subtitle: Text("Posté le ${e['createdAt']?.toString().substring(0, 10) ?? ""}"),
      ),
    );
  }

  SliverAppBar _appBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.primary,
      title: const Text('SPORT NUTRITION', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      actions: [
        // BOUTON DE CHAT PRIVÉ (Coach <-> User)
        IconButton(
            icon: const Icon(Icons.chat_bubble, color: Colors.white),
            onPressed: () {
              // LOGIQUE DYNAMIQUE :
              // Si je suis un User, j'écris au Coach (ID fixe ou récupéré)
              // Si je suis un Coach, je devrais normalement choisir un User (ici on met un ID de test)
              Navigator.push(context, MaterialPageRoute(builder: (_) => PrivateChatScreen(
                  api: widget.api,
                  targetUserId: widget.api.role == 'coach' ? "65f123abc..." : "65f456def...", // REMPLACER PAR TES IDS MONGODB
                  targetName: widget.api.role == 'coach' ? "Mon User" : "Mon Coach"
              )));
            }),
        IconButton(icon: const Icon(Icons.person), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UserProfileScreen(api: widget.api)))),
        IconButton(icon: const Icon(Icons.logout), onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false)),
      ],
    );
  }

  Widget _welcomeCard() {
    return Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFF4FACFE)])),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Salut ${widget.api.role} ! 👋', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const Text('Prêt pour ta séance ?', style: TextStyle(color: Colors.white70)),
      ]),
    );
  }

  Widget _quickActions() {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      _actionCard(Icons.restaurant, 'Repas', AppColors.secondary),
      _actionCard(Icons.fitness_center, 'Sport', AppColors.primary),
      _actionCard(Icons.calculate, 'BMR', AppColors.accent),
    ]);
  }

  Widget _actionCard(IconData icon, String label, Color color) {
    return Expanded(child: Container(margin: const EdgeInsets.symmetric(horizontal: 4), padding: const EdgeInsets.symmetric(vertical: 15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]),
        child: Column(children: [Icon(icon, color: color), const SizedBox(height: 5), Text(label, style: const TextStyle(fontSize: 12))])));
  }
}