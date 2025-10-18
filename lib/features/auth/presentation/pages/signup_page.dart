import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/data/bd_regions.dart';
import '../../../../core/validators/validators.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/toast.dart';
import '../../domain/user_model.dart';
import '../providers/auth_provider.dart';

class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _age = TextEditingController();
  final _gender = TextEditingController();
  static const _genders = ['Male', 'Female'];
  String? _division;
  String? _district;
  final _exactLocation = TextEditingController();

  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _age.dispose();
    _gender.dispose();
    _exactLocation.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final repo = ref.read(authRepositoryProvider);
      final userModel = AppUser(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        age: int.tryParse(_age.text.trim()) ?? 0,
        gender: _gender.text.trim(),
        division: _division ?? '',
        district: _district ?? '',
        exactLocation: _exactLocation.text.trim(),
      );

      final res = await repo.signUpWithEmail(
        email: _email.text.trim(),
        password: _password.text,
        user: userModel,
      );

      if (res != null && res.user != null) {
        // signed up - may need email confirm
        showToast(
          context,
          'Sign up successful. Please verify your email to continue.',
          success: true,
        );
        if (context.mounted) context.go('/login');
      } else {
        showToast(context, 'Sign up failed.', success: false);
      }
    } catch (e) {
      _show(e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  void _show(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final divisions = BdRegions.divisions;
    final districts = BdRegions.districtsByDivision(_division);
    return Scaffold(
      appBar: AppBar(title: const Text('Create your account')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextField(
                        controller: _name,
                        label: 'Full name',
                        validator: (v) => Validators.required(v, 'Name'),
                      ),
                      const SizedBox(height: 8),
                      CustomTextField(
                        controller: _email,
                        label: 'Email',
                        validator: Validators.email,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 8),
                      CustomTextField(
                        controller: _password,
                        label: 'Password',
                        obscure: true,
                        validator: Validators.password,
                      ),
                      const SizedBox(height: 8),
                      CustomTextField(
                        controller: _phone,
                        label: 'Phone',
                        validator: Validators.phone,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 8),
                      CustomTextField(
                        controller: _age,
                        label: 'Age',
                        validator: Validators.age,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _gender.text.isEmpty ? null : _gender.text,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Gender'),
                        items: _genders
                            .map(
                              (g) => DropdownMenuItem(value: g, child: Text(g)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _gender.text = v ?? ''),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Gender is required'
                            : null,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _division,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Division',
                        ),
                        items: divisions
                            .map(
                              (d) => DropdownMenuItem(value: d, child: Text(d)),
                            )
                            .toList(),
                        onChanged: (v) => setState(() {
                          _division = v;
                          _district = null;
                        }),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Division is required'
                            : null,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _district,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'District',
                        ),
                        items: districts
                            .map(
                              (d) => DropdownMenuItem(value: d, child: Text(d)),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _district = v),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'District is required'
                            : null,
                      ),
                      const SizedBox(height: 8),
                      CustomTextField(
                        controller: _exactLocation,
                        label: 'Exact Location',
                        validator: (v) =>
                            Validators.required(v, 'Exact location'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _signup,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Create account'),
                ),
              ),
              TextButton(
                onPressed: () => context.go('/login'),
                child: const Text('Already have an account? Sign in'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
