import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'config/theme/app_theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/folders/bloc/folder_bloc.dart';
import 'features/folders/screens/folder_list_screen.dart';
import 'features/audios/bloc/audio_bloc.dart';
import 'features/audios/bloc/audio_player_bloc.dart';
import 'features/notes/bloc/note_bloc.dart';

import 'features/theme/bloc/theme_cubit.dart';

import 'features/home/bloc/home_bloc.dart';
import 'features/home/bloc/home_event.dart';
import 'features/home/screens/main_navigation_screen.dart';
import 'features/splash/screens/splash_screen.dart';

import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('audios'); // Store lists of audios
  await Hive.openBox('folders'); // Store lists of folders
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AuthBloc()..add(const AuthCheckRequested()),
        ),
        BlocProvider(create: (context) => ThemeCubit()),
        BlocProvider(create: (context) => AudioBloc()),
        BlocProvider(create: (context) => AudioPlayerBloc()),
        BlocProvider(create: (context) => NoteBloc()),

        BlocProvider(create: (context) => HomeBloc()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'HPAudio',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state is AuthLoading) {
                  return const SplashScreen();
                }
                if (state is AuthAuthenticated) {
                  return const MainNavigationScreen();
                }
                return const LoginScreen();
              },
            ),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
