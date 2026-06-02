import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:edu_nexus_pro/core/constants/app_colors.dart';
import 'package:edu_nexus_pro/features/auth/data/models/user_model.dart';
import 'package:edu_nexus_pro/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:edu_nexus_pro/features/dashboard/admin/pages/admin_dashboard.dart';
import 'package:edu_nexus_pro/features/dashboard/student/pages/student_dashboard.dart';
import 'package:edu_nexus_pro/features/dashboard/teacher/pages/teacher_dashboard.dart';

class MainLayout extends StatefulWidget {
  final UserModel user;

  const MainLayout({super.key, required this.user});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.user.role == 'admin') {
      return const AdminDashboard();
    }

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: const Text("EduNexus Pro"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(LogoutRequested());
            },
          )
        ],
      ),
      body: _getBody(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _getBody() {
    switch (_currentIndex) {
      case 0:
        return widget.user.role == 'teacher'
            ? TeacherDashboard(user: widget.user)
            : StudentDashboard(user: widget.user);
      case 1:
        return const Center(child: Text("Notifications (Coming Soon)", style: TextStyle(color: Colors.white)));
      case 2:
        return const Center(child: Text("Profile Settings (Coming Soon)", style: TextStyle(color: Colors.white)));
      default:
        return const SizedBox();
    }
  }

  Widget _buildBottomNav() {
    return Container(
      margin: const EdgeInsets.all(20),
      height: 70,
      decoration: BoxDecoration(
        color: AppColors.backgroundDark.withOpacity(0.8),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: Colors.white10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.dashboard_rounded, 0),
            _buildNavItem(Icons.notifications_rounded, 1),
            _buildNavItem(Icons.person_rounded, 2),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index) {
    final isSelected = _currentIndex == index;
    final primaryColor = Theme.of(context).primaryColor;

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor.withOpacity(0.2) : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isSelected ? primaryColor : Colors.grey,
          size: 28,
        ),
      ),
    );
  }
}