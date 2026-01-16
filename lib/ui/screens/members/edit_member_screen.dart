import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/members_provider.dart';
import '../../../models/member_model.dart';

class EditMemberScreen extends StatefulWidget {
  final MemberModel member;

  const EditMemberScreen({
    super.key,
    required this.member,
  });

  @override
  State<EditMemberScreen> createState() => _EditMemberScreenState();
}

class _EditMemberScreenState extends State<EditMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _planController;
  late String _status;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.member.name);
    _planController = TextEditingController(text: widget.member.plan);
    _status = widget.member.status;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _planController.dispose();
    super.dispose();
  }

  void _updateMember() async {
    if (!_formKey.currentState!.validate()) return;

    final updatedMember = widget.member.copyWith(
      name: _nameController.text.trim(),
      plan: _planController.text.trim(),
      status: _status,
    );

    final success = await context.read<MembersProvider>().updateMember(
      widget.member.id!,
      updatedMember,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Member updated ✅')),
      );
      Navigator.pop(context);
    } else {
      final errorMessage = context.read<MembersProvider>().errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage ?? 'Failed to update member')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Member')),
      body: Consumer<MembersProvider>(
        builder: (context, membersProvider, child) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _planController,
                    decoration: const InputDecoration(
                      labelText: 'Plan',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _status,
                    items: const [
                      DropdownMenuItem(value: 'Active', child: Text('Active')),
                      DropdownMenuItem(value: 'Expired', child: Text('Expired')),
                    ],
                    onChanged: (v) => setState(() => _status = v!),
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: membersProvider.isLoading ? null : _updateMember,
                      child: membersProvider.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Update'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}