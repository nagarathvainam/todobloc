
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/auth_bloc.dart';
import 'bloc/todo_bloc.dart';
import 'screens/login_screen.dart';
import 'screens/todo_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
  final username = prefs.getString('username') ?? '';
  
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()),
        BlocProvider(create: (_) => TodoBloc()),
      ],
      child: MyApp(isLoggedIn: isLoggedIn, username: username),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final String username;

  const MyApp({super.key, required this.isLoggedIn, required this.username});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Local Login & Todos',
      home: isLoggedIn ? TodoScreen(username: username) : LoginScreen(),
    );
  }
}
