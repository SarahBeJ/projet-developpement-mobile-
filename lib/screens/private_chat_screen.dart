import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../services/api_service.dart';
import '../theme/app_colors.dart';

class PrivateChatScreen extends StatefulWidget {
  final ApiService api;
  final String targetUserId;
  final String targetName;

  const PrivateChatScreen({
    super.key,
    required this.api,
    required this.targetUserId,
    required this.targetName
  });

  @override
  State<PrivateChatScreen> createState() => _PrivateChatScreenState();
}

class _PrivateChatScreenState extends State<PrivateChatScreen> {
  late IO.Socket socket;
  final TextEditingController _msgCtrl = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];

  @override
  void initState() {
    super.initState();
    _connectSocket();
  }

  void _connectSocket() {
    // Port 5000 pour le serveur Node.js / Socket.io
    socket = IO.io('http://10.0.2.2:5000', IO.OptionBuilder()
        .setTransports(['websocket'])
        .build());

    socket.emit('join', widget.api.userId);

    socket.on('receive_message', (data) {
      if (mounted) {
        setState(() => _messages.add(data));
      }
    });
  }

  void _sendMessage() {
    if (_msgCtrl.text.trim().isEmpty) return;

    final data = {
      'from': widget.api.userId,
      'fromName': widget.api.role == 'coach' ? "Coach" : "User",
      'to': widget.targetUserId,
      'message': _msgCtrl.text.trim(),
    };

    socket.emit('send_message', data);
    setState(() => _messages.add(data));
    _msgCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.targetName),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (ctx, i) {
                bool isMe = _messages[i]['from'] == widget.api.userId;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.primary : Colors.grey[300],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      _messages[i]['message'] ?? "",
                      style: TextStyle(color: isMe ? Colors.white : Colors.black),
                    ),
                  ),
                );
              },
            ),
          ),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _msgCtrl,
              decoration: const InputDecoration(hintText: "Écrire un message..."),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: AppColors.primary),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    socket.disconnect();
    super.dispose();
  }
}