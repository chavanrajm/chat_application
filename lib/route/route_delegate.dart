import 'package:chat_application/features/chat/chat_list_screen.dart';
import 'package:chat_application/features/chat/inidividual_chat_screen.dart';
import 'package:chat_application/features/login/login_screen.dart';
import 'package:chat_application/features/users/user_list_screen.dart';
import 'package:chat_application/route/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GoRouter router = GoRouter(
  redirect: (context, state) async {
    final isLoggedIn = FirebaseAuth.instance.currentUser != null;
    final isLoggingIn = state.uri.path == AppRoutes.login;

    var pref = await SharedPreferences.getInstance();
    var user = pref.getString('user');

    if (!isLoggedIn || user == null) {
      // Not logged in → allow only login screen
      return isLoggingIn ? null : AppRoutes.login;
    }

    if (isLoggedIn && isLoggingIn && user != null) {
      // Already logged in and trying to access login → redirect to chat
      return AppRoutes.chatList;
    }

    // Otherwise: allow access
    return null;
  },

  initialLocation: AppRoutes.chatList,
  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.chatList,
      builder: (context, state) => const ChatListScreen(),
    ),
    GoRoute(
      path: AppRoutes.userList,
      builder: (context, state) => const UserListScreen(),
    ),
    GoRoute(
      path: AppRoutes.individualChat,
      builder: (context, state) => IndividualChatScreen(
        receiverId: (state.extra as Map<String, dynamic>)['receiverId'],
        userData: (state.extra as Map<String, dynamic>)['userData'],
      ),
    ),
  ],
);
