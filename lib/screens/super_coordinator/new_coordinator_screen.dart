import 'package:flutter/material.dart';

import '../../data/auth_repository.dart';
import '../../data/coordinator_repository.dart';
import '../../data/services.dart';
import '../../models/app_user.dart';
import '../../theme/app_theme.dart';

class NewCoordinatorScreen extends StatefulWidget {
  const NewCoordinatorScreen({super.key});

  @override
  State<NewCoordinatorScreen> createState() => _NewCoordinatorScreenState();
}

class _NewCoordinatorScreenState extends State<NewCoordinatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  bool _hidePassword = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final password = _password.text;
    try {
      final coordinator = await coordinatorRepository.createCoordinator(
        NewCoordinator(
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          temporaryPassword: password,
        ),
      );
      if (!mounted) return;
      await _showCreated(coordinator, _email.text.trim(), password);
      if (!mounted) return;
      _reset();
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't create coordinator account. Try again.");
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _reset() {
    _formKey.currentState?.reset();
    _name.clear();
    _email.clear();
    _phone.clear();
    _password.clear();
  }

  Future<void> _showCreated(AppUser c, String email, String password) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Coordinator Created'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(email),
            const SizedBox(height: 14),
            const Text(
              'Temporary password',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            SelectableText(
              password,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Give these to the coordinator. They will be asked to choose '
                  'their own password when they first log in.',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('DONE'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person_add_rounded, size: 48, color: AppColors.red),
                    const SizedBox(width: 8),
                    Text('New Coordinator', style: text.titleLarge),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Register a new coordinator account',
                  style: text.bodyMedium?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'NAME'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? "Enter the coordinator's name"
                      : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'EMAIL ADDRESS'),
                  validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch((v ?? '').trim())
                      ? null
                      : 'Enter a valid email address',
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'PHONE NUMBER'),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _password,
                  obscureText: _hidePassword,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: 'TEMPORARY PASSWORD',
                    hintText: 'At least 6 characters',
                    suffixIcon: IconButton(
                      icon: Icon(_hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                      onPressed: () =>
                          setState(() => _hidePassword = !_hidePassword),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Use at least 6 characters'
                      : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: text.bodyMedium?.copyWith(color: AppColors.red),
                  ),
                ],
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _saving ? null : _create,
                  child: _saving
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text('CREATE COORDINATOR'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
