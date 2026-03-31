import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/home_screen.dart';
import 'screens/about_screen.dart';
import 'screens/contact_screen.dart';

void main() {
  runApp(MyApp());
}

/// ---------------- Auth Service for Route Guards ----------------
class AuthService extends ChangeNotifier {
  bool isLoggedIn = false;

  void login() {
    isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    notifyListeners();
  }
}

final authService = AuthService();

/// ---------------- GoRouter Setup ----------------
final _router = GoRouter(
  refreshListenable: authService, // re-check redirect automatically
  redirect: (context, state) {
    final loggedIn = authService.isLoggedIn;
    final goingToLogin = state.matchedLocation == '/login';

    // Protect dashboard or profile screens
    if (!loggedIn && (state.matchedLocation == '/dashboard' || state.matchedLocation.startsWith('/profile'))) {
      return '/login';
    }

    if (loggedIn && goingToLogin) return '/'; // prevent back to login
    return null; // allow navigation
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => HomeScreen(),
    ),
    GoRoute(
      path: '/about',
      builder: (context, state) => AboutScreen(),
    ),
    GoRoute(
      path: '/contact',
      builder: (context, state) => ContactScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => LoginScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => DashboardScreen(),
    ),
    GoRoute(
      path: '/profile/:id',
      builder: (context, state) => ProfileScreen(
        userId: state.pathParameters['id']!,
      ),
    ),
  ],
);

/// ---------------- MyApp ----------------
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}

/// ---------------- Additional Screens ----------------

class LoginScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            authService.login();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Logged in!')),
            );
          },
          child: Text('Login'),
        ),
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Dashboard')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Welcome to Dashboard!', style: TextStyle(fontSize: 24)),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                authService.logout();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Logged out!')),
                );
              },
              child: Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final String userId;

  const ProfileScreen({required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Profile $userId')),
      body: Center(
        child: Text('Profile Screen for User ID: $userId', style: TextStyle(fontSize: 20)),
      ),
    );
  }
}