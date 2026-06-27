import 'package:flutter/material.dart';
import 'package:socket_io_app/screens/profile_page.dart';
import 'package:socket_io_app/src/foundation/msg_widget/other_msg_widget.dart';
import 'package:socket_io_app/src/foundation/msg_widget/own_msg_widget.dart';
import '../models/msg_model.dart';
import '../services/socket_service.dart';
import 'package:intl/intl.dart';

class GroupPage extends StatefulWidget {
  final String userName;
  final String userId;

  const GroupPage({
    super.key,
    required this.userName,
    required this.userId,
  });

  @override
  State<GroupPage> createState() => _GroupPageState();
}

class _GroupPageState extends State<GroupPage> {
  final SocketService socketService = SocketService();

  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  List<MsgModel> messages = [];

  @override
  void initState() {
    super.initState();

    socketService.connect();

    socketService.listenMessage((data) {
      final msg = MsgModel(
        id: data['id'] ?? '',
        sender: data['sender'],
        message: data['message'],
        type: data['type'],
        timestamp: DateTime.now(),
      );

      setState(() {
        messages.add(msg);
      });

      scrollToBottom();
    });
  }

  void scrollToBottom() {
    Future.delayed(
      const Duration(milliseconds: 100),
      () {
        if (scrollController.hasClients) {
          scrollController.animateTo(
            scrollController.position.maxScrollExtent,
            duration:
                const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      },
    );
  }

  void sendMessage() {
    String text = messageController.text.trim();

    if (text.isEmpty) return;

    MsgModel ownMessage = MsgModel(
      id: DateTime.now()
          .millisecondsSinceEpoch
          .toString(),
      sender: widget.userName,
      message: text,
      type: "own",
      timestamp: DateTime.now(),
    );

    setState(() {
      messages.add(ownMessage);
    });

    socketService.sendMessage({
      "id": ownMessage.id,
      "sender": widget.userName,
      "message": text,
      "type": "other",
      "userId": widget.userId,
      "timestamp":
          ownMessage.timestamp.toIso8601String(),
    });

    messageController.clear();

    scrollToBottom();
  }

  String formatTime(DateTime time) {
    return DateFormat('hh:mm a').format(time);
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    socketService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Group Chat"),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfilePage(
                    userName: widget.userName,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];

                if (msg.sender ==
                    widget.userName) {
                  return OwnMsgWidget(
                    sender: msg.sender,
                    message: msg.message,
                    time: formatTime(
                      msg.timestamp,
                    ),
                  );
                }

                return OtherMsgWidget(
                  sender: msg.sender,
                  message: msg.message,
                  time: formatTime(
                    msg.timestamp,
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller:
                          messageController,
                      decoration:
                          const InputDecoration(
                        hintText:
                            "Type a message",
                        border:
                            OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    onPressed: sendMessage,
                    icon: const Icon(
                      Icons.send,
                      color: Colors.teal,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}