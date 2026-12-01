import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'splash.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (details) => Material(
        color: Colors.black,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Text('${details.exception}',
                style: const TextStyle(color: Colors.orange, fontSize: 12)),
          ),
        ),
      );
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0A0A0A)));
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const FineFixApp());
}

class FineFixApp extends StatelessWidget {
  const FineFixApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FineFix',
      theme: FF.theme(),
      home: const SplashScreen(),
    );
  }
}

