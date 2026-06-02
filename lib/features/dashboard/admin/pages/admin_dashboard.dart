import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/neon_button.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'admin_users_page.dart'; // Oldin yozganimiz

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Admin oynasi odatda keng ekranlarda bo'ladi
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: Row(
        children: [
          // 1. SIDEBAR
          Container(
            width: 250,
            decoration: BoxDecoration(
              color: AppColors.surfaceGlass.withOpacity(0.05),
              border: Border(right: BorderSide(color: Colors.white.withOpacity(0.1))),
            ),
            child: Column(
              children: [
                const SizedBox(height: 30),
                const Icon(Icons.admin_panel_settings, size: 50, color: AppColors.defaultPrimary),
                const SizedBox(height: 10),
                const Text("ADMIN PANEL", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
                const SizedBox(height: 50),
                _buildMenuItem(0, "Dashboard", Icons.dashboard),
                _buildMenuItem(1, "Users", Icons.people),
                _buildMenuItem(2, "Finances", Icons.attach_money),
                _buildMenuItem(3, "Settings", Icons.settings),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: NeonButton(
                    text: "LOGOUT",
                    icon: Icons.logout,
                    color: AppColors.error,
                    onPressed: () {
                      context.read<AuthBloc>().add(LogoutRequested());
                    },
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // 2. MAIN CONTENT AREA
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: _buildContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardHome();
      case 1:
      // Admin user o'z markaz ID sini bilishi kerak.
      // Hozir soddalik uchun qattiq kodlaymiz yoki AuthBloc dan olamiz.
      // Real loyihada: context.read<AuthBloc>().state.user.centerId
        final authState = context.read<AuthBloc>().state;
        if (authState is AuthAuthenticated) {
          return AdminUsersPage(centerId: authState.user.centerId);
        }
        return const Center(child: Text("User not loaded"));
      default:
        return const Center(child: Text("Coming Soon...", style: TextStyle(color: Colors.white, fontSize: 30)));
    }
  }

  Widget _buildDashboardHome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Welcome back, Admin", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
        const SizedBox(height: 30),
        Row(
          children: [
            Expanded(child: _buildStatCard("Total Students", "1,240", Colors.blue)),
            const SizedBox(width: 20),
            Expanded(child: _buildStatCard("Teachers", "42", Colors.orange)),
            const SizedBox(width: 20),
            Expanded(child: _buildStatCard("Revenue (Month)", "\$45,000", Colors.green)),
          ],
        ),
        const SizedBox(height: 40),
        const Text("Recent Activity", style: TextStyle(color: Colors.white70, fontSize: 18)),
        const SizedBox(height: 20),
        Expanded(
          child: GlassContainer(
            child: ListView.separated(
              itemCount: 10,
              separatorBuilder: (c, i) => const Divider(color: Colors.white10),
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.circle, size: 10, color: AppColors.defaultPrimary),
                  title: Text("New student registered #${1000 + index}", style: const TextStyle(color: Colors.white)),
                  trailing: const Text("2 mins ago", style: TextStyle(color: Colors.grey)),
                );
              },
            ),
          ),
        )
      ],
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return GlassContainer(
      height: 140,
      color: color.withOpacity(0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics, color: color, size: 30),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          Text(title, style: TextStyle(color: Colors.white.withOpacity(0.7))),
        ],
      ),
    );
  }

  Widget _buildMenuItem(int index, String title, IconData icon) {
    final isSelected = _selectedIndex == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? AppColors.defaultPrimary : Colors.grey),
      title: Text(title, style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      tileColor: isSelected ? Colors.white.withOpacity(0.05) : null,
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
    );
  }
}