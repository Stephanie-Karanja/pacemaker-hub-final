import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/school.dart';
import '../../widgets/fade_route.dart';
import '../../widgets/red_action_button.dart';
import 'school_tarl_screen.dart';

/// "Follow TaRL per school": pick a school to see its TaRL camp.
class TarlProgressScreen extends StatefulWidget {
  const TarlProgressScreen({super.key});

  @override
  State<TarlProgressScreen> createState() => _TarlProgressScreenState();
}

class _TarlProgressScreenState extends State<TarlProgressScreen> {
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
      final schools = await schoolRepository.getSchools();
      if (!mounted) return;
      setState(() => _schools = schools);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't load the schools.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
            Text('Follow TaRL per school', style: text.titleLarge),
            const SizedBox(height: 20),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null) ...[
              Text(_error!, style: text.bodyMedium),
              TextButton(onPressed: _load, child: const Text('Try again')),
            ] else
              for (final school in _schools)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RedActionButton(
                    label: school.name,
                    onTap: () => Navigator.of(context).push(
                      fadeRoute(SchoolTarlScreen(school: school)),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}