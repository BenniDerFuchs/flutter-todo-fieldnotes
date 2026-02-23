import 'package:flutter/material.dart';
import 'features/notes/presentation/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const FieldNotesApp());
}

class FieldNotesApp extends StatefulWidget {
  const FieldNotesApp({super.key});

  @override
  State<FieldNotesApp> createState() => _FieldNotesAppState();
}

class _FieldNotesAppState extends State<FieldNotesApp> {
  ThemeMode _themeMode = ThemeMode.light;
  static const _themeKey = 'theme_mode';
  @override
void initState() {
  super.initState();
  _loadTheme();
}

Future<void> _loadTheme() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_themeKey);

  if (saved == 'dark') {
    setState(() {
      _themeMode = ThemeMode.dark;
    });
  }
}

  Future<void> _toggleTheme() async {
  final prefs = await SharedPreferences.getInstance();

  setState(() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  });

  await prefs.setString(
    _themeKey,
    _themeMode == ThemeMode.dark ? 'dark' : 'light',
  );
}

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FieldNotes',
      themeMode: _themeMode,
      theme: ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.blue,
    brightness: Brightness.light,
  ),
  useMaterial3: true,
),
darkTheme: ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.blue,
    brightness: Brightness.dark,
  ),
  useMaterial3: true,
),
      home: HomeScreen(
        onToggleTheme: _toggleTheme,
        themeMode: _themeMode,
      ),
    );
  }
}