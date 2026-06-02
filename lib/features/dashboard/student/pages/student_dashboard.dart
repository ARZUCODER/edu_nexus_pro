import 'package:flutter/material.dart';
import 'package:edu_nexus_pro/core/constants/app_colors.dart';
import 'package:edu_nexus_pro/core/widgets/glass_container.dart';
import 'package:edu_nexus_pro/core/widgets/neon_button.dart';
import 'package:edu_nexus_pro/features/attendance/student/pages/student_scan_page.dart';
import 'package:edu_nexus_pro/features/auth/data/models/user_model.dart';

class StudentDashboard extends StatelessWidget {
  final UserModel user;

  const StudentDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildProfileCard(user),
          const SizedBox(height: 30),

          NeonButton(
            text: "SCAN ATTENDANCE",
            icon: Icons.qr_code_scanner,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StudentScanPage(
                    studentId: user.uid,
                    centerId: user.centerId,
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 30),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text("MY STATS", style: TextStyle(color: AppColors.textSecondary)),
          ),
          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: GlassContainer(
                  child: Column(
                    children: [
                      const Icon(Icons.monetization_on, color: Colors.amber, size: 30),
                      const SizedBox(height: 10),
                      Text("${user.coins}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const Text("EduCoins", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: GlassContainer(
                  child: Column(
                    children: [
                      const Icon(Icons.verified, color: AppColors.success, size: 30),
                      const SizedBox(height: 10),
                      Text("${user.skipPasses}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const Text("Skip Passes", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(UserModel user) {
    return GlassContainer(
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.defaultPrimary,
            child: Text(user.role[0].toUpperCase(), style: const TextStyle(fontSize: 24, color: Colors.white)),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.email.split('@')[0], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              Text("ID: ${user.uid.substring(0, 5)}...", style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}