import 'package:flutter/material.dart';

import '../../data/http_volunteer_repository.dart';
import '../../data/services.dart';
import '../../models/school.dart';
import '../../models/volunteer.dart';
import '../../theme/app_theme.dart';

class ManageVolunteersScreen extends StatefulWidget {
  const ManageVolunteersScreen({super.key});

  @override
  State<ManageVolunteersScreen> createState() => _ManageVolunteersScreenState();
}

class _ManageVolunteersScreenState extends State<ManageVolunteersScreen> {
  List<Volunteer> _volunteers = [];
  List<School> _schools = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final vols = await volunteerRepository.getVolunteers();
      final schs = await schoolRepository.getSchools();
      if (!mounted) return;
      setState(() {
        _volunteers = vols;
        _schools = schs;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = "Couldn't load volunteers list.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _editVolunteer(Volunteer v) async {
    String selectedSchool = v.schoolName;
    
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Manage ${v.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Current School: ${v.schoolName}', style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              const Text('Reassign School (Future Work Only):', style: TextStyle(fontSize: 12, color: AppColors.muted)),
              const SizedBox(height: 4),
              DropdownButton<String>(
                value: selectedSchool.isNotEmpty && _schools.any((s) => s.name == selectedSchool)
                    ? selectedSchool
                    : (_schools.isNotEmpty ? _schools.first.name : null),
                isExpanded: true,
                items: [
                  for (final s in _schools)
                    DropdownMenuItem(value: s.name, child: Text(s.name)),
                ],
                onChanged: (val) {
                  if (val != null) setDialogState(() => selectedSchool = val);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('CANCEL'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(dialogCtx).pop();
                if (volunteerRepository is HttpVolunteerRepository) {
                  final sch = _schools.firstWhere(
                    (s) => s.name == selectedSchool,
                    orElse: () => School(id: '', name: selectedSchool),
                  );
                  await (volunteerRepository as HttpVolunteerRepository).updateSchool(v.id, sch.id, sch.name);
                  _loadData();
                }
              },
              child: const Text('SAVE SCHOOL'),
            ),
          ],
        ),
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Row(
              children: [
                const Icon(Icons.manage_accounts_rounded, size: 48, color: AppColors.red),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Manage Volunteers',
                    style: text.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Reassign school for future work or manage status',
              style: text.bodyMedium?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 24),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_error != null) ...[
              Text(_error!, style: text.bodyMedium),
              TextButton(onPressed: _loadData, child: const Text('Try again')),
            ] else
              for (final v in _volunteers)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    title: Text(v.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${v.schoolName} • Cohort ${v.cohort}'),
                    trailing: TextButton(
                      onPressed: () => _editVolunteer(v),
                      child: const Text('EDIT'),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
