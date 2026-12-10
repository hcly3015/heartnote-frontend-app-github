import 'package:tdesign_flutter/tdesign_flutter.dart';

import 'api.dart';
import 'l10n/app_localizations.dart';
import 'strings.dart';
import 'ui.dart';

const checkinMoods = ['HAPPY', 'CALM', 'CONFUSED', 'ANXIOUS', 'LOW'];

IconData _moodIcon(String mood) => switch (mood) {
  'HAPPY' => Icons.wb_sunny_outlined,
  'CALM' => Icons.spa_outlined,
  'CONFUSED' => Icons.help_outline_rounded,
  'ANXIOUS' => Icons.waves_rounded,
  'LOW' => Icons.nights_stay_outlined,
  _ => Icons.circle_outlined,
};

class MoodCheckin extends StatefulWidget {
  const MoodCheckin({super.key, required this.api});
  final HeartNoteApi api;

  @override
  State<MoodCheckin> createState() => _MoodCheckinState();
}

class _MoodCheckinState extends State<MoodCheckin> {
  AppLocalizations get s => context.l10n;
  late Future<List<Json>> history;
  String? selectedMood;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    history = widget.api.list('/moods');
  }

  Future<void> save(String mood) async {
    setState(() {
      busy = true;
      selectedMood = mood;
    });
    await runAction(context, () async {
      await widget.api.request(
        '/moods/today',
        method: 'PUT',
        body: {'mood': mood},
      );
      if (mounted) {
        setState(() {
          history = widget.api.list('/moods');
        });
      }
    });
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.sm),
    child: Board(
      color: paper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wb_sunny_outlined, size: 18, color: clay),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Text(
                  s.moodCheckin,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            children: [
              for (final mood in checkinMoods)
                ChoiceChip(
                  avatar: Icon(
                    _moodIcon(mood),
                    size: 15,
                    color: selectedMood == mood ? clay : inkMuted,
                  ),
                  label: Text(moodLabels(s)[mood]!),
                  selected: selectedMood == mood,
                  showCheckmark: false,
                  onSelected: busy ? null : (_) => save(mood),
                ),
            ],
          ),
          FutureBuilder<List<Json>>(
            future: history,
            builder: (context, snap) {
              final values = snap.data ?? [];
              if (values.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: Space.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(height: 1),
                    const SizedBox(height: Space.sm),
                    Text(
                      s.pastWeek,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: inkMuted),
                    ),
                    const SizedBox(height: Space.xs),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final row in values)
                          FlatTag(
                            '${row['checkin_date']} · ${moodLabels(s)[row['mood_code']] ?? ''}',
                            background: paper,
                            foreground: inkSecondary,
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}

class CapsulePage extends StatefulWidget {
  const CapsulePage({super.key, required this.api, required this.copyText});
  final HeartNoteApi api;
  final UiCopyText copyText;
  @override
  State<CapsulePage> createState() => _CapsulePageState();
}

class _CapsulePageState extends State<CapsulePage> {
  AppLocalizations get s => context.l10n;
  final title = TextEditingController();
  final content = TextEditingController();
  final searchInput = TextEditingController();
  String search = '';
  String statusFilter = 'ALL';
  late Future<List<Json>> data;
  int days = 7;
  bool busy = false;

  String get _listPath => Uri(
    path: '/capsules',
    queryParameters: {
      if (search.isNotEmpty) 'q': search,
      if (statusFilter != 'ALL') 'status': statusFilter,
    },
  ).toString();

  @override
  void initState() {
    super.initState();
    data = widget.api.list(_listPath);
  }

  @override
  void dispose() {
    title.dispose();
    content.dispose();
    searchInput.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final next = widget.api.list(_listPath);
    setState(() {
      data = next;
    });
    try {
      await next;
    } catch (_) {
      // Handled by FutureBuilder error state.
    }
  }

  void _applyFilter({String? status}) {
    setState(() {
      search = searchInput.text.trim();
      if (status != null) statusFilter = status;
      data = widget.api.list(_listPath);
    });
  }

  Future<void> seal() async {
    if (title.text.trim().isEmpty || content.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.missingCapsule)));
      return;
    }
    setState(() => busy = true);
    await runAction(context, () async {
      await widget.api.request(
        '/capsules',
        method: 'POST',
        body: {
          'title': title.text.trim(),
          'content': content.text.trim(),
          'delayDays': days,
        },
      );
      if (!mounted) return;
      title.clear();
      content.clear();
      setState(() {
        data = widget.api.list(_listPath);
      });
    });
    if (mounted) setState(() => busy = false);
  }

  Future<void> open(Json row) => runAction(context, () async {
    final letter = await widget.api.object('/capsules/${row['id']}');
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${letter['title']}'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            child: Text(
              letter['content']?.toString() ?? s.stillSealed,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.close),
          ),
        ],
      ),
    );
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.copyText('capsule_page_title', s.timeCapsule)),
    ),
    body: contentList([
      Board(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.futureSelf, style: Theme.of(context).textTheme.titleLarge),
            CopyNote(widget.copyText('capsule_page_desc', s.futureCaption)),
            const SizedBox(height: Space.md),
            TextField(
              controller: title,
              maxLength: 120,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: s.letterTitle),
            ),
            const SizedBox(height: Space.sm),
            TextField(
              controller: content,
              minLines: 4,
              maxLines: 10,
              maxLength: 10000,
              decoration: InputDecoration(labelText: s.letterBody),
            ),
            const SizedBox(height: Space.sm),
            Text(s.sealDuration, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: Space.xs),
            Wrap(
              spacing: Space.xs,
              runSpacing: Space.xs,
              children: [
                for (final n in [7, 30, 90, 180])
                  ChoiceChip(
                    label: Text(s.days(n)),
                    selected: days == n,
                    showCheckmark: false,
                    onSelected: busy ? null : (_) => setState(() => days = n),
                  ),
              ],
            ),
            const SizedBox(height: Space.lg),
            ActionButton(
              loading: busy,
              onPressed: busy ? null : seal,
              icon: Icons.mark_email_unread_outlined,
              child: Text(s.sealLetter),
            ),
          ],
        ),
      ),
      SectionLabel(s.timeCapsule),
      ListFilterToolbar(
        searchController: searchInput,
        searchHint: s.capsuleSearch,
        onSearch: () => _applyFilter(),
        onRefresh: _reload,
        refreshLabel: s.poolRefresh,
        statusOptions: [
          ('ALL', s.allStatus),
          ('SEALED', s.capsuleSealed),
          ('UNLOCKED', s.capsuleUnlockedStatus),
        ],
        selectedStatus: statusFilter,
        onSelectStatus: (value) => _applyFilter(status: value),
      ),
      FutureBuilder<List<Json>>(
        future: data,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const LinearProgressIndicator(
              color: clay,
              backgroundColor: hairline,
            );
          }
          if (snap.hasError) {
            return ErrorState(
              message: failureText(s, snap.error),
              retryLabel: s.retry,
              onRetry: () => setState(() {
                data = widget.api.list(_listPath);
              }),
            );
          }
          final rows = snap.data ?? <Json>[];
          if (rows.isEmpty) {
            return EmptyState(
              message: s.noCapsules,
              icon: Icons.mark_email_unread_outlined,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final row in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.sm),
                  child: Board(
                    accentColor: enabled(row['readable'])
                        ? successColor
                        : goldColor,
                    onTap: enabled(row['readable']) ? () => open(row) : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.md,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: enabled(row['readable'])
                                ? successSoft
                                : goldSoft,
                            borderRadius: BorderRadius.circular(Radii.md),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            enabled(row['readable'])
                                ? Icons.mail_outline_rounded
                                : Icons.lock_outline_rounded,
                            color: enabled(row['readable'])
                                ? successColor
                                : goldColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: Space.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${row['title']}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 5),
                              FlatTag(
                                enabled(row['readable'])
                                    ? s.availableLetter
                                    : s.sealedUntil(
                                        row['unlock_at']?.toString() ?? '—',
                                      ),
                                background: enabled(row['readable'])
                                    ? successSoft
                                    : goldSoft,
                                foreground: enabled(row['readable'])
                                    ? successColor
                                    : goldColor,
                              ),
                            ],
                          ),
                        ),
                        if (enabled(row['readable'])) ...[
                          const SizedBox(width: Space.xs),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: inkMuted,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ], onRefresh: _reload),
  );
}
