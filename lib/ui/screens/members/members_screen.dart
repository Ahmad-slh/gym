import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/members_provider.dart';
import 'add_member_screen.dart';
import 'edit_member_screen.dart';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  void _deleteMember(BuildContext context, String memberId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this member?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final success = await context.read<MembersProvider>().deleteMember(memberId);
      if (context.mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Member deleted ✅')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Members'),
      ),
      body: Consumer<MembersProvider>(
        builder: (context, membersProvider, child) {
          if (membersProvider.isLoading && membersProvider.members.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (membersProvider.members.isEmpty) {
            return const Center(child: Text('No members found'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: membersProvider.members.length,
            itemBuilder: (context, index) {
              final member = membersProvider.members[index];

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(member.name[0].toUpperCase()),
                  ),
                  title: Text(member.name),
                  subtitle: Text(
                    'Plan: ${member.plan} • ${member.status}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditMemberScreen(member: member),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteMember(context, member.id!),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddMemberScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}