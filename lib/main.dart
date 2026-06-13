import 'package:flutter/material.dart';
import 'package:transss/homepage.dart';
import 'login.dart';
import 'util/local_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isLoggedIn = await LocalStorage.isLoggedIn();

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: isLoggedIn ? const Homepage() : const Login(),
    ),
  );
}
