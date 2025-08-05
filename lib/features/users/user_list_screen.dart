import 'dart:convert';

import 'package:chat_application/route/app_routes.dart';
import 'package:chat_application/route/route_delegate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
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
      appBar: AppBar(title: const Text('Users')),

      body: userData != null
          ? FirestoreListView(
              query: FirebaseFirestore.instance
                  .collection('users')
                  .where('phone', isNotEqualTo: userData!['phone']),
              itemBuilder: (context, documentSnapshot) {
                return UserWidget(
                  userData: documentSnapshot.data(),
                  docId: documentSnapshot.id,
                );
              },
            )
          : SizedBox.shrink(),
    );
  }
}

class UserWidget extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String docId;
  const UserWidget({super.key, required this.userData, required this.docId});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        router.pushReplacement(
          AppRoutes.individualChat,
          extra: {'userData': userData, 'receiverId': docId},
        );
      },
      child: ListTile(title: Text(userData['name'])),
    );
  }
}
