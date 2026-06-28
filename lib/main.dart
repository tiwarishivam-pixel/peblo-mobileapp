import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/story_provider.dart';
import 'screens/story_screen.dart';

void main() {
  runApp(const PebloApp());
}

class PebloApp extends StatelessWidget {
  const PebloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StoryProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Peblo - AI Story Buddy',
        theme: ThemeData(
          fontFamily: 'Nunito', // Kid-friendly font — add to pubspec
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const StoryScreen(),
      ),
    );
  }
}