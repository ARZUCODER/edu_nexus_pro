import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_colors.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/branding/presentation/bloc/theme_bloc.dart';
import 'features/intro/splash_page.dart'; // Oldin yozgan SplashPage
import 'features/intro/setup_data_page.dart';
import 'injection_container.dart' as di;
import 'firebase_options.dart'; // flutterfire configure dan keyin paydo bo'ladi

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase-ni ishga tushirish
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Dependency Injection-ni ishga tushirish
  await di.init();

  runApp(const EduNexusApp());
}

class EduNexusApp extends StatelessWidget {
  const EduNexusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // 1. Theme Bloc (Global)
        BlocProvider<ThemeBloc>(
          create: (_) => di.sl<ThemeBloc>(),
        ),
        // 2. Auth Bloc (Global) - yaratilishi bilan sessiyani tekshiradi
        BlocProvider<AuthBloc>(
          create: (_) => di.sl<AuthBloc>()..add(CheckAuthSession()),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: 'EduNexus Pro',
            debugShowCheckedModeBanner: false,
            // Dynamic Theme qo'llash
            theme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: AppColors.backgroundDark,
              primaryColor: themeState.primaryColor,
              useMaterial3: true,
              colorScheme: ColorScheme.dark(
                primary: themeState.primaryColor,
                secondary: themeState.primaryColor,
                background: AppColors.backgroundDark,
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.transparent,
                elevation: 0,
              ),
            ),
            // Splash Page birinchi bo'lib ochiladi
            home: const SetupDataPage(),
          );
        },
      ),
    );
  }
}