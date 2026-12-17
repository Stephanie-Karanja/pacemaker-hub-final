import 'package:flutter/material.dart';

import '../../data/http_announcement_repository.dart';
import '../../data/services.dart';
import '../../models/announcement.dart';
import '../../theme/app_theme.dart';

class AppNoticeScreen extends StatefulWidget {
  const AppNoticeScreen({super.key});

  @override
  State<AppNoticeScreen> createState() => _AppNoticeScreenState();
}

class _AppNoticeScreenState extends State<AppNoticeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _message = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      if (announcementRepository is HttpAnnouncementRepository) {
        await (announcementRepository as HttpAnnouncementRepository).createAnnouncement(
          message: _message.text.trim(),
          audience: Audience.everyone,
          type: 'app_notice',
        );
      } else {
        await announcementRepository.createAnnouncement(
          message: _message.text.trim(),
          audience: Audience.everyone,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('App Notice sent to everyone!')),
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't send app notice. Try again.");
    } finally {
      if (mounted) setState(() => _sending = false);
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.campaign_rounded, size: 48, color: AppColors.red),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Send App Notice',
                        style: text.titleLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'System-wide announcement sent to all volunteers and coordinators',
                  style: text.bodyMedium?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _message,
                  maxLines: 5,
                  maxLength: 500,
                  decoration: const InputDecoration(
                    labelText: 'NOTICE MESSAGE',
                    hintText: 'Type system notice here...',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter a message'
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
                  onPressed: _sending ? null : _send,
                  child: _sending
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text('SEND NOTICE NOW'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
