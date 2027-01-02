import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'blocs/chapter_bloc.dart';
import 'blocs/settings_bloc.dart';
import 'views/chapter_info_view.dart';
import 'views/contextual_map_view.dart';
import 'views/landing_view.dart';
import 'views/library_view.dart';
import 'views/quiz_view.dart';
import 'services/db_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Idempotent: seeds chapters 1..10 and the quiz_result table without
  // touching existing progress.
  await DBService.initializeDB();

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ChapterBloc()..add(LoadChapters())),
        BlocProvider(create: (context) => SettingsBloc()..add(LoadSettings())),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) => MaterialApp(
          theme: ThemeData(
              fontFamily: "Arial",
              colorScheme: settingsState.highContrast
                  ? _highContrastScheme
                  : const ColorScheme.light(
                      surface: Color.fromARGB(246, 246, 248, 218),
                      surfaceContainerHighest: Color.fromARGB(235, 242, 242, 235),
                      primary: Color.fromARGB(106, 130, 175, 218),
                      primaryFixed: Color.fromARGB(149, 10, 100, 142),
                      secondary: Color.fromARGB(153, 20, 46, 50),
                      tertiary: Color.fromARGB(255, 27, 59, 73),
                      onPrimaryFixedVariant: Color.fromARGB(100, 120, 170, 200),
                      onPrimary: Color.fromARGB(255, 7, 8, 8),
                      onSecondary: Color.fromARGB(255, 195, 203, 203),
                      onSurface: Color.fromARGB(255, 7, 8, 8)),
              useMaterial3: true),
          debugShowCheckedModeBanner: false,
          initialRoute: '/',
          routes: {
            '/': (context) => const LandingView(),
            '/contextual_map': (BuildContext context) => const ContextualMap(),
            '/chapter_info': (BuildContext context) => const ChapterInfo(),
            '/quiz': (BuildContext context) => const QuizView(),
            '/library': (BuildContext context) => const LibraryView(),
          },
        ),
      ),
    );
  }

  /// Strong blues on white, near-black text: legible in bright classrooms.
  static const ColorScheme _highContrastScheme = ColorScheme.light(
    surface: Colors.white,
    surfaceContainerHighest: Colors.white,
    primary: Color(0xFF0035AD),
    primaryFixed: Color(0xFF0035AD),
    secondary: Color(0xFF101E22),
    tertiary: Color(0xFF001D4A),
    onPrimaryFixedVariant: Color(0xFFBBD0F5),
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: Color(0xFF0A0A0A),
  );
}
