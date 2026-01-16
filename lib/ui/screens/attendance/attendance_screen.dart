import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/members_provider.dart';
import '../../../providers/attendance_provider.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  void _markAttendance(BuildContext context, String memberId, String memberName) async {
    final attendanceProvider = context.read<AttendanceProvider>();
    final success = await attendanceProvider.markAttendance(
      memberId: memberId,
      memberName: memberName,
    );

    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Attendance marked for $memberName ✅')),
      );
    } else {
      final errorMessage = attendanceProvider.errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage ?? 'Failed to mark attendance'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().toString().split(' ')[0];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
      ),
      body: Consumer2<MembersProvider, AttendanceProvider>(
        builder: (context, membersProvider, attendanceProvider, child) {
          if (membersProvider.members.isEmpty) {
            return const Center(child: Text('No members found'));
          }

          final todayAttendance = attendanceProvider.getAttendanceByDate(today);
          final attendedMemberIds = todayAttendance.map((a) => a.memberId).toSet();

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: membersProvider.members.length,
            itemBuilder: (context, index) {
              final member = membersProvider.members[index];
              final hasAttended = attendedMemberIds.contains(member.id);

              return Card(
                margin: const EdgeInsets.all(8),
                color: hasAttended ? Colors.green.shade50 : null,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: hasAttended ? Colors.green : Colors.grey,
                    child: Text(
                      member.name[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(member.name),
                  subtitle: Text(member.plan),
                  trailing: hasAttended
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : ElevatedButton(
                    onPressed: attendanceProvider.isLoading
                        ? null
                        : () => _markAttendance(
                      context,
                      member.id!,
                      member.name,
                    ),
                    child: const Text('Mark'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}