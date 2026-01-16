import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/members_provider.dart';
import '../../../providers/attendance_provider.dart';
import '../../widgets/stats_card.dart';
import '../../widgets/dashboard_card.dart';
import '../members/members_screen.dart';
import '../attendance/attendance_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gym Dashboard'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().signOut();
            },
          ),
        ],
      ),
      body: Consumer3<AuthProvider, MembersProvider, AttendanceProvider>(
        builder: (context, authProvider, membersProvider, attendanceProvider, child) {
          final user = authProvider.currentUser;

          if (user == null) {
            return const Center(child: Text('User data not found'));
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // ===================== 📊 STATS =====================
                Row(
                  children: [
                    // 👥 Members count
                    Expanded(
                      child: StatsCard(
                        title: 'Members',
                        icon: Icons.people,
                        count: membersProvider.totalMembers,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 📅 Attendance today
                    Expanded(
                      child: StatsCard(
                        title: 'Today Attendance',
                        icon: Icons.event_available,
                        count: attendanceProvider.todayAttendanceCount,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // 🧑‍🏫 Active Members count
                StatsCard(
                  title: 'Active Members',
                  icon: Icons.fitness_center,
                  count: membersProvider.activeMembers,
                  color: Colors.orange,
                ),
                const SizedBox(height: 16),

                // ===================== 🧭 DASHBOARD =====================
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    children: [
                      if (user.isAdmin || user.isTrainer)
                        DashboardCard(
                          icon: Icons.people,
                          title: 'Members',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MembersScreen(),
                              ),
                            );
                          },
                        ),
                      if (user.isAdmin)
                        const DashboardCard(
                          icon: Icons.fitness_center,
                          title: 'Trainers',
                        ),
                      if (user.isAdmin || user.isTrainer)
                        DashboardCard(
                          icon: Icons.event_available,
                          title: 'Attendance',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AttendanceScreen(),
                              ),
                            );
                          },
                        ),
                      if (user.isAdmin)
                        const DashboardCard(
                          icon: Icons.payment,
                          title: 'Subscriptions',
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}