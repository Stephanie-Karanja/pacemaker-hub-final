import 'package:flutter/material.dart';

import '../../data/http_school_repository.dart';
import '../../data/services.dart';
import '../../models/school.dart';
import '../../theme/app_theme.dart';

class ManageSchoolsScreen extends StatefulWidget {
  const ManageSchoolsScreen({super.key});

  @override
  State<ManageSchoolsScreen> createState() => _ManageSchoolsScreenState();
}

class _ManageSchoolsScreenState extends State<ManageSchoolsScreen> {
  List<School> _schools = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final list = await schoolRepository.getSchools();
      if (!mounted) return;
      setState(() => _schools = list);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't load schools.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addSchool() async {
    final nameCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final boysCtrl = TextEditingController();
    final girlsCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Add New School'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'SCHOOL NAME'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: locCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'LOCATION'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: boysCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'WHOLE-SCHOOL BOYS'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: girlsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'WHOLE-SCHOOL GIRLS'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final loc = locCtrl.text.trim();
              final boys = int.tryParse(boysCtrl.text.trim()) ?? 0;
              final girls = int.tryParse(girlsCtrl.text.trim()) ?? 0;

              if (name.isEmpty) return;
              Navigator.of(dialogCtx).pop();

              if (schoolRepository is HttpSchoolRepository) {
                await (schoolRepository as HttpSchoolRepository).addSchool(
                  name: name,
                  location: loc,
                  boys: boys,
                  girls: girls,
                );
                _load();
              }
            },
            child: const Text('ADD SCHOOL'),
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.red,
        foregroundColor: Colors.white,
        onPressed: _addSchool,
        icon: const Icon(Icons.add),
        label: const Text('ADD SCHOOL'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 96),
          children: [
            Row(
              children: [
                const Icon(Icons.domain_rounded, size: 48, color: AppColors.red),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Registered Schools',
                    style: text.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Sole place schools are created in Pacemaker Hub',
              style: text.bodyMedium?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 24),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_error != null) ...[
              Text(_error!, style: text.bodyMedium),
              TextButton(onPressed: _load, child: const Text('Try again')),
            ] else
              for (final s in _schools)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      s.totalStudents != null && s.totalStudents! > 0
                          ? '${s.location ?? ''} • ${s.totalStudents} total students (${s.boys ?? 0} boys, ${s.girls ?? 0} girls)'
                          : '${s.location ?? 'Location not specified'} • Details pending',
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
