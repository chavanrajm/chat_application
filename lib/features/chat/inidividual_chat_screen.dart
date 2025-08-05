import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class IndividualChatScreen extends StatefulWidget {
  final String receiverId;
  final Map<String, dynamic> userData;

  const IndividualChatScreen({
    super.key,
    required this.receiverId,
    required this.userData,
  });

  @override
  State<IndividualChatScreen> createState() => _IndividualChatScreenState();
}

class _IndividualChatScreenState extends State<IndividualChatScreen> {
  final TextEditingController _messageController = TextEditingController();

  Map<String, dynamic>? userData;

  void getUserFromLocalStorage() async {
    await Future.delayed(Duration(milliseconds: 300));
    var pref = await SharedPreferences.getInstance();
    setState(() {
      userData = jsonDecode(pref.getString('user')!);
    });
  }

  void sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final messageData = {
      'text': text,
      'senderId': userData!['userId'],
      'timestamp': FieldValue.serverTimestamp(),
    };

    WriteBatch batch = FirebaseFirestore.instance.batch();

    // Sender side
    DocumentReference senderChatDoc = FirebaseFirestore.instance
        .collection('users')
        .doc(userData!['userId'])
        .collection('chats')
        .doc(widget.receiverId);

    DocumentReference senderMessageCollection = senderChatDoc
        .collection('messages')
        .doc();

    batch.set(senderChatDoc, {'isDummy': true}); // Ensure chat doc exists
    batch.set(senderMessageCollection, messageData);

    // Receiver side
    DocumentReference receiverChatDoc = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.receiverId)
        .collection('chats')
        .doc(userData!['userId']);

    DocumentReference receiverMessageCollection = receiverChatDoc
        .collection('messages')
        .doc();

    batch.set(receiverChatDoc, {'isDummy': true}); // Ensure chat doc exists
    batch.set(receiverMessageCollection, messageData);

    await batch.commit();
    _messageController.clear();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getUserFromLocalStorage();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _messageController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.userData['name'])),
      body: Column(
        children: [
          Expanded(
            child: userData != null
                ? FirestoreListView(
                    query: FirebaseFirestore.instance
                        .collection('users')
                        .doc(userData!['userId'])
                        .collection('chats')
                        .doc(widget.receiverId)
                        .collection('messages'),
                    itemBuilder: (context, snap) {
                      bool isMe =
                          snap.data()['senderId'] == userData!['userId'];
                      return Container(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isMe ? Colors.blueAccent : Colors.grey[300],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            snap.data()['text'],
                            style: TextStyle(
                              color: isMe ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : SizedBox(),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: sendMessage,
                  icon: const Icon(Icons.send),
                  color: Colors.blue,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
