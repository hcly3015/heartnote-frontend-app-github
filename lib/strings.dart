import 'package:flutter/widgets.dart';

import 'api.dart';
import 'l10n/app_localizations.dart';

typedef UiCopyText = String Function(String key, String fallback);

extension LocalizedContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

Map<String, String> categoryLabels(AppLocalizations s) => {
  'WORK': s.catWork,
  'LOVE': s.catLove,
  'FAMILY': s.catFamily,
  'EMOTION': s.catEmotion,
  'GROWTH': s.catGrowth,
};

Map<String, String> moodLabels(AppLocalizations s) => {
  'ANXIOUS': s.moodAnxious,
  'CONFUSED': s.moodConfused,
  'LOW': s.moodLow,
  'STRESSED': s.moodStressed,
  'CALM': s.moodCalm,
  'HAPPY': s.moodHappy,
};

String stateLabel(AppLocalizations s, Object? state) => switch (state) {
  'WAIT_FIRST' => s.waitingReply,
  'REPLIED' => s.replied,
  'HAS_FOLLOWUP' => s.newFollowUp,
  'CLOSED' => s.closedState,
  'PENDING' => s.pendingReview,
  'APPROVED' => s.approved,
  'REJECTED' => s.rejected,
  _ => state?.toString() ?? '',
};

String relativeTime(AppLocalizations s, Object? value) {
  if (value == null) return '';
  final raw = value.toString().replaceFirst(' ', 'T');
  final parsed = DateTime.tryParse(
    RegExp(r'(Z|[+-]\d\d:\d\d)$').hasMatch(raw) ? raw : '$raw+08:00',
  );
  if (parsed == null) return '';
  final diff = DateTime.now().difference(parsed);
  if (diff.inMinutes < 1) return s.justNow;
  if (diff.inHours < 1) return s.minutesAgo(diff.inMinutes);
  if (diff.inDays < 1) return s.hoursAgo(diff.inHours);
  return s.daysAgo(diff.inDays);
}

String failureText(AppLocalizations s, Object? error) {
  if (error is! ApiFailure) return s.requestError;
  if (error.problem == ApiProblem.connection) return s.networkError;
  if (error.problem == ApiProblem.timeout) return s.timeout;
  if (error.problem == ApiProblem.invalidResponse) return s.invalidResponse;
  if (s.localeName.startsWith('zh') && error.message.isNotEmpty) {
    return error.message;
  }
  return switch (error.status) {
    401 => s.expired,
    403 => s.forbidden,
    404 => s.notFound,
    409 => s.conflict,
    >= 500 => s.serverError,
    _ => s.requestError,
  };
}

(String, String) notificationText(AppLocalizations s, Json row) =>
    switch (row['notify_type']) {
      'REPLY_DELIVERED' => (s.replyDelivered, s.replyDeliveredDetail),
      'REPLY_REJECTED' => (
        s.replyNeedsRevision,
        row['content']?.toString() ?? '',
      ),
      'CAPSULE_UNLOCKED' => (s.capsuleUnlocked, s.capsuleUnlockedDetail),
      _ => (row['title']?.toString() ?? '', row['content']?.toString() ?? ''),
    };
