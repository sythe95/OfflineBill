import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const backupPlatformChannel = MethodChannel('offlinebill/backup');

class BackupReminderStatus {
  BackupReminderStatus.fromMap(Map<String, Object?> data)
      : enabled = data['enabled'] as bool,
        monthly = data['monthly'] as bool,
        notificationsAllowed = data['notificationsAllowed'] as bool,
        due = data['due'] as bool,
        lastShared = switch (data['lastShared']) {
          final int value => DateTime.fromMillisecondsSinceEpoch(value),
          _ => null,
        };

  final bool enabled;
  final bool monthly;
  final bool notificationsAllowed;
  final bool due;
  final DateTime? lastShared;
}

final backupReminderStatusProvider = FutureProvider<BackupReminderStatus?>((ref) async {
  try {
    final status = await backupPlatformChannel.invokeMapMethod<String, Object?>('reminderStatus');
    return status == null ? null : BackupReminderStatus.fromMap(status);
  } on MissingPluginException {
    return null;
  }
});
