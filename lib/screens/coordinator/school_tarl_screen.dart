import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/learner.dart';
import '../../models/school.dart';
import '../../models/school_learner.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fade_route.dart';
import 'learner_progress_screen.dart';

/// One school's TaRL camp: how many learners, boys and girls, and the list
/// of learners. Tap a name to see how that learner is doing.
class SchoolTarlScreen extends StatefulWidget {
  const SchoolTarlScreen({super.key, required this.school});

  final School school;

  @override
  State<SchoolTarlScreen> createState() => _SchoolTarlScreenState();
}

class _SchoolTarlScreenState extends State<SchoolTarlScreen> {
  List<SchoolLearner> _learners = [];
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
      final learners =
      await tarlProgressRepository.getSchoolLearners(widget.school.name);
      if (!mounted) return;
      setState(() => _learners = learners);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't load the learners.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _part(int n, String one, String many) => '$n ${n == 1 ? one : many}';

  Widget _summaryCard() {
    final total = _learners.length;
    final boys = _learners.where((l) => l.learner.gender == Gender.boy).length;
    final girls = total - boys;

    const white = TextStyle(color: Colors.white);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.red,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: total == 0
          ? Text(
        'No learners have been enrolled at ${widget.school.name} yet.',
        style: white.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
      )
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.school.name} has ${_part(total, 'learner', 'learners')} '
                'in the TaRL Camp',
            style: white.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${_part(boys, 'boy', 'boys')} and ${_part(girls, 'girl', 'girls')}',
            style: white.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap on their names to view progress',
            style: white.copyWith(fontSize: 12),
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null) ...[
              Text(_error!, style: text.bodyMedium),
              TextButton(onPressed: _load, child: const Text('Try again')),
            ] else ...[
              _summaryCard(),
              const SizedBox(height: 16),
              for (final l in _learners)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: AppColors.field,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.of(context).push(
                        fadeRoute(LearnerProgressScreen(schoolLearner: l)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l.learner.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded,
                                color: AppColors.muted),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}