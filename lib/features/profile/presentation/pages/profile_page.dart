import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/toast.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/profile_provider.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _genderCtrl = TextEditingController();
  final _divisionCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _exactCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // load profile on first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(profileProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _ageCtrl.dispose();
    _genderCtrl.dispose();
    _divisionCtrl.dispose();
    _districtCtrl.dispose();
    _exactCtrl.dispose();
    super.dispose();
  }

  void _populateControllers() {
    final p = ref.read(profileProvider).profile;
    if (p == null) return;
    _nameCtrl.text = p.name ?? '';
    _emailCtrl.text = p.email ?? '';
    _phoneCtrl.text = p.phone ?? '';
    _ageCtrl.text = p.age?.toString() ?? '';
    _genderCtrl.text = p.gender ?? '';
    _divisionCtrl.text = p.division ?? '';
    _districtCtrl.text = p.district ?? '';
    _exactCtrl.text = p.exactLocation ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileProvider);
    final controller = ref.read(profileProvider.notifier);
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('No user signed in')));
    }

    final editing = state.editing;

    if (!editing && state.profile != null) {
      // keep controllers up-to-date when entering edit
      _populateControllers();
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : (state.profile == null)
          ? const Center(child: Text('Profile not found'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: kPrimaryColor,
                      child: Text(
                        (state.profile!.name ?? user.email ?? 'U')
                            .trim()
                            .characters
                            .first
                            .toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.profile!.name ?? 'Your name',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            state.profile!.email ?? user.email ?? '',
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        controller.toggleEditing();
                        if (!editing) _populateControllers();
                      },
                      icon: Icon(editing ? Icons.close : Icons.edit),
                      label: Text(editing ? 'Cancel' : 'Edit'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),

                // Details
                if (!editing) ...[
                  _readRow('Phone', state.profile!.phone ?? ''),
                  _readRow('Age', state.profile!.age?.toString() ?? ''),
                  _readRow('Gender', state.profile!.gender ?? ''),
                  _readRow('Division', state.profile!.division ?? ''),
                  _readRow('District', state.profile!.district ?? ''),
                  _readRow(
                    'Exact location',
                    state.profile!.exactLocation ?? '',
                  ),
                ] else ...[
                  _editField('Name', _nameCtrl),
                  _editField('Email', _emailCtrl),
                  _editField(
                    'Phone',
                    _phoneCtrl,
                    keyboard: TextInputType.phone,
                  ),
                  _editField('Age', _ageCtrl, keyboard: TextInputType.number),
                  _editField('Gender', _genderCtrl),
                  _editField('Division', _divisionCtrl),
                  _editField('District', _districtCtrl),
                  _editField('Exact location', _exactCtrl, maxLines: 2),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async {
                            final updated = state.profile!.copyWith(
                              name: _nameCtrl.text.trim(),
                              email: _emailCtrl.text.trim(),
                              phone: _phoneCtrl.text.trim(),
                              age: int.tryParse(_ageCtrl.text.trim()),
                              gender: _genderCtrl.text.trim(),
                              division: _divisionCtrl.text.trim(),
                              district: _districtCtrl.text.trim(),
                              exactLocation: _exactCtrl.text.trim(),
                            );
                            controller.updateLocal(updated);
                            await controller.save();
                            if (mounted) {
                              showToast(
                                context,
                                'Profile updated',
                                success: true,
                              );
                            }
                          },
                          child: const Text('Save'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            controller.toggleEditing();
                          },
                          child: const Text('Cancel'),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () async {
                    final authRepo = ref.read(authRepositoryProvider);
                    await authRepo.signOut();
                    if (context.mounted) {
                      context.go('/login');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Sign out'),
                ),
              ],
            ),
    );
  }

  Widget _readRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value.isEmpty ? '-' : value)),
        ],
      ),
    );
  }

  Widget _editField(
    String label,
    TextEditingController ctrl, {
    TextInputType? keyboard,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            keyboardType: keyboard,
            maxLines: maxLines,
            decoration: const InputDecoration(
              isDense: true,
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}
