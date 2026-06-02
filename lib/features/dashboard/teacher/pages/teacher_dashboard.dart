import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:edu_nexus_pro/core/constants/app_colors.dart';
import 'package:edu_nexus_pro/core/widgets/glass_container.dart';
import 'package:edu_nexus_pro/features/attendance/teacher/pages/teacher_qr_page.dart';
import 'package:edu_nexus_pro/features/auth/data/models/user_model.dart';
import 'package:edu_nexus_pro/features/branding/presentation/bloc/theme_bloc.dart';
import 'package:edu_nexus_pro/features/quiz/presentation/pages/quiz_generator_page.dart';

class TeacherDashboard extends StatelessWidget {
  final UserModel user;

  const TeacherDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 30),
          const Text("QUICK ACTIONS", style: TextStyle(color: AppColors.textSecondary, letterSpacing: 1.5)),
          const SizedBox(height: 20),

          GlassContainer(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.qr_code_2, size: 40, color: Colors.white),
                  title: const Text("Davomatni Boshlash", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("QR Kod generatsiya qilish", style: TextStyle(color: Colors.grey)),
                  trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TeacherQrPage(centerId: user.centerId),
                      ),
                    );
                  },
                ),
                const Divider(color: Colors.white24),
                ListTile(
                  leading: const Icon(Icons.psychology, size: 40, color: Colors.white),
                  title: const Text("AI Test Tuzish", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Gemini yordamida avtomatik test", style: TextStyle(color: Colors.grey)),
                  trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizGeneratorPage(
                          centerId: user.centerId,
                          teacherId: user.uid,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),
          const Text("STATISTICS", style: TextStyle(color: AppColors.textSecondary, letterSpacing: 1.5)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _buildStatCard("Active Students", "142", Colors.purple)),
              const SizedBox(width: 15),
              Expanded(child: _buildStatCard("Avg Attendance", "94%", Colors.blue)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Hello, Teacher", style: TextStyle(color: state.primaryColor, fontSize: 16)),
                const SizedBox(height: 5),
                const Text("Dashboard", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
            if (state.logoUrl != null && state.logoUrl!.isNotEmpty)
              CircleAvatar(
                radius: 25,
                backgroundImage: NetworkImage(state.logoUrl!),
                backgroundColor: Colors.transparent,
              )
            else
              const CircleAvatar(radius: 25, child: Icon(Icons.person)),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return GlassContainer(
      color: color.withOpacity(0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 5),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.white70)),
        ],
      ),
    );
  }
}