import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../injection_container.dart';
import '../../../auth/data/models/user_model.dart';
import '../bloc/admin_users_bloc.dart';

class AdminUsersPage extends StatelessWidget {
  final String centerId;

  const AdminUsersPage({super.key, required this.centerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<AdminUsersBloc>()..add(LoadCenterUsers(centerId)),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("User Management", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 20),
              Expanded(
                child: BlocBuilder<AdminUsersBloc, AdminUsersState>(
                  builder: (context, state) {
                    if (state is AdminUsersLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is AdminUsersError) {
                      return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
                    } else if (state is AdminUsersLoaded) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Teachers Column
                          Expanded(
                            child: Column(
                              children: [
                                const Text("Teachers", style: TextStyle(fontSize: 20, color: Colors.white70)),
                                const SizedBox(height: 10),
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: state.teachers.length,
                                    itemBuilder: (context, index) => _UserCard(user: state.teachers[index]),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 20),
                          // Students Column
                          Expanded(
                            child: Column(
                              children: [
                                const Text("Students", style: TextStyle(fontSize: 20, color: Colors.white70)),
                                const SizedBox(height: 10),
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: state.students.length,
                                    itemBuilder: (context, index) => _UserCard(user: state.students[index]),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final UserModel user;

  const _UserCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassContainer(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: user.role == 'teacher' ? Colors.orange : Colors.blue,
              child: Text(user.role[0].toUpperCase()),
            ),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.email, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text("Coins: ${user.coins} | Skips: ${user.skipPasses}", style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white54),
              onPressed: () {
                // Edit user dialog logic here
              },
            )
          ],
        ),
      ),
    );
  }
}