import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ChatScreen extends StatefulWidget {
  final String receiverId;
  final String receiverName;
  final String profilePic;

  const ChatScreen({
    Key? key,
    required this.receiverId,
    required this.receiverName,
    required this.profilePic,
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> messages = [];
  final ScrollController _scrollController = ScrollController();
  final String _baseUrl1 = "https://b51t8n56-5001.inc1.devtunnels.ms/api/message/";
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    fetchMessages();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  void fetchMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');

    final response = await http.get(
      Uri.parse('$_baseUrl1/${widget.receiverId}'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> fetchedMessages = jsonDecode(response.body);
      setState(() {
        messages.clear();
        messages.addAll(fetchedMessages.map((msg) => {
          'text': msg['text'],
          'image': msg['image'],
          'time': DateFormat('HH:mm').format(DateTime.parse(msg['createdAt'])),
          'isMe': msg['senderId'] != widget.receiverId,
          'status': 'sent',
        }));
        _loading = false;
      });
      scrollToBottom();
    } else {
      setState(() {
        _loading = false;
      });
    }
  }

  void sendMessage() async {
    if (_controller.text.trim().isEmpty) return;

    final tempMessage = {
      'text': _controller.text,
      'time': DateFormat('HH:mm').format(DateTime.now()),
      'isMe': true,
      'status': 'sending',
    };

    setState(() {
      messages.add(tempMessage);
    });
    scrollToBottom();

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');

    final messageText = _controller.text;
    _controller.clear();

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl1/send/${widget.receiverId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'text': messageText}),
      );

      setState(() {
        tempMessage['status'] = response.statusCode == 201 ? 'sent' : 'failed';
      });
    } catch (e) {
      setState(() {
        tempMessage['status'] = 'failed';
      });
    }
  }

  Future<void> sendImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    final bytes = await File(pickedFile.path).readAsBytes();
    final base64Image = base64Encode(bytes);

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');

    final tempMessage = {
      'image': null,
      'time': DateFormat('HH:mm').format(DateTime.now()),
      'isMe': true,
      'status': 'sending',
    };

    setState(() {
      messages.add(tempMessage);
    });
    scrollToBottom();

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl1/send/${widget.receiverId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'image': 'data:image/jpeg;base64,$base64Image'}),
      );

      final data = jsonDecode(response.body);

      setState(() {
        messages.remove(tempMessage);
        messages.add({
          'image': data['image'],
          'time': DateFormat('HH:mm').format(DateTime.now()),
          'isMe': true,
          'status': 'sent',
        });
      });
      scrollToBottom();
    } catch (e) {
      setState(() {
        tempMessage['status'] = 'failed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5DDD5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundImage: widget.profilePic.isNotEmpty ? NetworkImage(widget.profilePic) : null,
              child: widget.profilePic.isEmpty ? const Icon(Icons.person, size: 24) : null,
            ),
            const SizedBox(width: 10),
            Text(widget.receiverName),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF1E40AF)))
                : messages.isEmpty
                ? const Center(child: Text("Start the conversation!"))
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                return Align(
                  alignment: message['isMe'] ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
                    decoration: BoxDecoration(
                      color: message['isMe'] ? const Color(0xFF1E40AF) : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(10),
                        topRight: const Radius.circular(10),
                        bottomLeft: message['isMe'] ? const Radius.circular(10) : Radius.zero,
                        bottomRight: message['isMe'] ? Radius.zero : const Radius.circular(10),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (message['image'] != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              message['image'],
                              width: 180,
                              height: 180,
                              fit: BoxFit.cover,
                            ),
                          ),
                        if (message['text'] != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              message['text'],
                              style: TextStyle(
                                fontSize: 16,
                                color: message['isMe'] ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              message['time'] ?? '',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                            if (message['isMe']) ...[
                              const SizedBox(width: 4),
                              if (message['status'] == 'sent')
                                const Icon(Icons.check, size: 16, color: Colors.white),
                              if (message['status'] == 'sending')
                                const Icon(Icons.access_time, size: 16, color: Colors.white),
                              if (message['status'] == 'failed')
                                const Icon(Icons.error_outline, size: 16, color: Colors.red),
                            ]
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.white,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.image, color: Color(0xFF1E40AF)),
                  onPressed: sendImage,
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Type a message",
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Color(0xFF1E40AF)),
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
