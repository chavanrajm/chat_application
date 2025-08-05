import 'dart:convert';

import 'package:chat_application/route/app_routes.dart';
import 'package:chat_application/route/route_delegate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  Map<String, dynamic>? userData;

  void getUserFromLocalStorage() async {
    await Future.delayed(Duration(milliseconds: 300));
    var pref = await SharedPreferences.getInstance();
    setState(() {
      userData = jsonDecode(pref.getString('user')!);
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getUserFromLocalStorage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        actions: [
          IconButton(
            onPressed: () async {
              var ref = await SharedPreferences.getInstance();
              ref.clear();
              await FirebaseAuth.instance.signOut();
              router.go(AppRoutes.login);
            },
            icon: Icon(Icons.logout_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          router.push(AppRoutes.userList);
        },
        child: const Icon(Icons.add),
      ),
      body: userData != null
          ? FirestoreListView(
              query: FirebaseFirestore.instance
                  .collection('users')
                  .doc(userData!['userId'])
                  .collection('chats'),
              itemBuilder: (context, documentSnapshot) {
                return ChatWidget(userId: documentSnapshot.id);
              },
            )
          : SizedBox.shrink(),
    );
  }
}

class ChatWidget extends StatefulWidget {
  final String userId;
  const ChatWidget({super.key, required this.userId});

  @override
  State<ChatWidget> createState() => _ChatWidgetState();
}

class _ChatWidgetState extends State<ChatWidget> {
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    try {
      final docSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .get();

      if (docSnapshot.exists) {
        setState(() {
          var map = docSnapshot.data() as Map<String, dynamic>;
          map.addAll({'userId': docSnapshot.id});
          userData = map;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        userData = {"error": e.toString()};
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (userData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return InkWell(
      onTap: () {
        router.push(
          AppRoutes.individualChat,
          extra: {'receiverId': userData!['userId'], 'userData': userData},
        );
      },
      child: ListTile(title: Text(userData!['name'])),
    );
  }
}
