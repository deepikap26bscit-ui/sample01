import 'package:material_ui/material_ui.dart';

import '../theme/speakora_theme.dart';

/// Shows a clean confirmation dialog before logging out of Speakora.
Future<bool> showLogoutConfirmDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const Key('logout-confirm-dialog'),
      backgroundColor: SpeakoraTheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: const Row(
        children: [
          Icon(Icons.logout_rounded, color: SpeakoraTheme.primary, size: 22),
          SizedBox(width: 10),
          Flexible(
            child: Text(
              'Log out?',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: const Text(
        'Your saved words, streaks, and progress stay safely stored on this device.',
        style: TextStyle(
          fontSize: 13.5,
          height: 1.4,
          color: SpeakoraTheme.inkMuted,
        ),
      ),
      actions: [
        TextButton(
          key: const Key('logout-cancel-btn'),
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          key: const Key('logout-confirm-btn'),
          onPressed: () => Navigator.of(ctx).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: SpeakoraTheme.primary,
          ),
          child: const Text('Log out'),
        ),
      ],
    ),
  );
  return confirmed == true;
}
