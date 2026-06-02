import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// AuthBloc va MainLayout importlari
import 'package:edu_nexus_pro/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:edu_nexus_pro/features/dashboard/presentation/pages/main_layout.dart';

// MUHIM: LoginScreenPlaceholder shu fayl ichida joylashgan
import 'package:edu_nexus_pro/main.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // Ilova ochilganda biroz kutish (animatsiya uchun)
    _checkSession();
  }

  void _checkSession() async {
    await Future.delayed(const Duration(seconds: 2));
    // Asl tekshiruv BlocListener ichida bo'ladi
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          // Agar user tizimga kirgan bo'lsa -> Dashboardga
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => MainLayout(user: state.user)),
          );
        } else if (state is AuthInitial || state is AuthFailureState) {
          // Agar user tizimga kirmagan bo'lsa -> Loginga
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const LoginScreenPlaceholder()),
          );
        }
      },
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo animatsiyasi
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(seconds: 1),
                builder: (context, double value, child) {
                  return Transform.scale(
                    scale: value,
                    child: const Icon(Icons.school_rounded, size: 100, color: Colors.white),
                  );
                },
              ),
              const SizedBox(height: 20),
              const Text(
                "EduNexus Pro",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 20),
              const CircularProgressIndicator(color: Colors.white54),
            ],
          ),
        ),
      ),
    );
  }
}