import 'dart:async';

import 'package:tdesign_flutter/tdesign_flutter.dart';

import 'api.dart';
import 'l10n/app_localizations.dart';
import 'strings.dart';
import 'ui.dart';

class RelaxPage extends StatelessWidget {
  const RelaxPage({
    super.key,
    required this.api,
    required this.features,
    this.description = '',
  });

  final HeartNoteApi api;
  final Json features;
  final String description;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final breathingEnabled = enabled(features['relax_breath_enabled']);
    final shredderEnabled = enabled(features['relax_shredder_enabled']);

    return contentList([
      if (description.isNotEmpty) CopyNote(description),
      if (breathingEnabled)
        _ToolEntry(
          title: s.breathing,
          caption: s.breathingEntryCaption,
          icon: Icons.air_rounded,
          featured: true,
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => _BreathingPage(api: api)),
          ),
        ),
      if (shredderEnabled)
        _ToolEntry(
          title: s.shredder,
          caption: s.shredderEntryCaption,
          icon: Icons.layers_clear_outlined,
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => _ShredderPage(api: api)),
          ),
        ),
      if (!breathingEnabled && !shredderEnabled)
        EmptyState(message: s.relaxUnavailable, icon: Icons.spa_outlined),
    ]);
  }
}

class _ToolEntry extends StatelessWidget {
  const _ToolEntry({
    required this.title,
    required this.caption,
    required this.icon,
    required this.onTap,
    this.featured = false,
  });

  final String title;
  final String caption;
  final IconData icon;
  final VoidCallback onTap;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: Board(
        color: featured ? claySoft : surface,
        borderColor: featured ? clayBorder : hairline,
        borderRadius: Radii.xl,
        padding: const EdgeInsets.all(Space.lg),
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: featured ? surface : paper,
                borderRadius: BorderRadius.circular(Radii.lg),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: clayHover, size: 26),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleLarge),
                  const SizedBox(height: Space.xxs),
                  Text(caption, style: textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(width: Space.xs),
            const Icon(Icons.chevron_right_rounded, color: inkSecondary),
          ],
        ),
      ),
    );
  }
}

enum _BreathPhase { inhale, hold, exhale }

class _BreathingPage extends StatefulWidget {
  const _BreathingPage({required this.api});

  final HeartNoteApi api;

  @override
  State<_BreathingPage> createState() => _BreathingPageState();
}

class _BreathingPageState extends State<_BreathingPage> {
  final _elapsed = Stopwatch();
  Timer? _timer;
  int _seconds = 0;
  bool _pattern478 = true;
  bool _saving = false;
  bool _confirmingExit = false;
  late Future<Json> _total;

  bool get _running => _timer != null;
  int get _holdSeconds => _pattern478 ? 7 : 4;
  int get _exhaleSeconds => _pattern478 ? 8 : 4;

  @override
  void initState() {
    super.initState();
    _total = widget.api.object('/relax/breath');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _elapsed.stop();
    super.dispose();
  }

  (_BreathPhase, int) get _phase {
    const inhaleEnd = 4;
    final holdEnd = inhaleEnd + _holdSeconds;
    final cycleEnd = holdEnd + _exhaleSeconds;
    final position = _seconds % cycleEnd;
    if (position < inhaleEnd) {
      return (_BreathPhase.inhale, inhaleEnd - position);
    }
    if (position < holdEnd) return (_BreathPhase.hold, holdEnd - position);
    return (_BreathPhase.exhale, cycleEnd - position);
  }

  void _start() {
    if (_running || _saving) return;
    _elapsed
      ..reset()
      ..start();
    setState(() {
      _seconds = 0;
      _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
        final now = _elapsed.elapsed.inSeconds.clamp(0, 3600);
        if (now == 3600) {
          unawaited(_finish());
        } else if (now != _seconds) {
          setState(() => _seconds = now);
        }
      });
    });
  }

  Future<void> _finish() async {
    if (!_running) return;
    _timer?.cancel();
    _elapsed.stop();
    final spent = _elapsed.elapsed.inSeconds.clamp(0, 3600);
    setState(() {
      _timer = null;
      _saving = spent > 0;
    });
    if (spent == 0) return;
    await runAction(context, () async {
      await widget.api.request(
        '/relax/breath',
        method: 'POST',
        body: {'seconds': spent},
      );
      if (mounted) {
        final total = widget.api.object('/relax/breath');
        setState(() {
          _total = total;
        });
      }
    });
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _confirmExit() async {
    if (_confirmingExit) return;
    _confirmingExit = true;
    final s = context.l10n;
    final finish = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.finishBreathingTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(s.continueBreathing),
          ),
          ActionButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(s.logBreathing),
          ),
        ],
      ),
    );
    _confirmingExit = false;
    if (!mounted || finish != true) return;
    await _finish();
    if (mounted && !_saving) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final theme = Theme.of(context).textTheme;
    final (phase, remaining) = _phase;
    final (cue, phaseColor, phaseFill, diameter) = switch (phase) {
      _BreathPhase.inhale => (s.inhale, clayHover, claySoft, 180.0),
      _BreathPhase.hold => (s.hold, goldColor, goldSoft, 180.0),
      _BreathPhase.exhale => (s.exhale, successColor, successSoft, 148.0),
    };
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final circleSize = _running && !reducedMotion ? diameter : 164.0;

    return PopScope<void>(
      canPop: !_running && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _running) unawaited(_confirmExit());
      },
      child: Scaffold(
        appBar: AppBar(title: Text(s.breathing)),
        body: contentList([
          Board(
            borderRadius: Radii.xl,
            padding: const EdgeInsets.symmetric(
              horizontal: Space.lg,
              vertical: Space.xl,
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 192,
                  child: Center(
                    child: AnimatedContainer(
                      duration: reducedMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 550),
                      curve: Curves.easeInOut,
                      width: circleSize,
                      height: circleSize,
                      padding: const EdgeInsets.all(Space.lg),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _running ? phaseFill : claySoft,
                        border: Border.all(
                          color: _running ? phaseColor : clayBorder,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _running
                              ? s.seconds(remaining)
                              : (_pattern478 ? '4·7·8' : '4·4·4'),
                          style: theme.displaySmall?.copyWith(
                            color: _running ? phaseColor : clayHover,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Space.md),
                if (_running)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      cue,
                      textAlign: TextAlign.center,
                      style: theme.headlineSmall,
                    ),
                  )
                else ...[
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('4-7-8')),
                      ButtonSegment(value: false, label: Text('4-4-4')),
                    ],
                    selected: {_pattern478},
                    onSelectionChanged: _saving
                        ? null
                        : (selection) =>
                              setState(() => _pattern478 = selection.single),
                  ),
                  const SizedBox(height: Space.sm),
                  Text(
                    [
                      '${s.inhale} ${s.seconds(4)}',
                      '${s.hold} ${s.seconds(_holdSeconds)}',
                      '${s.exhale} ${s.seconds(_exhaleSeconds)}',
                    ].join(' · '),
                    style: theme.bodySmall?.copyWith(color: inkSecondary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
          ActionButton(
            loading: _saving,
            onPressed: _saving ? null : (_running ? _finish : _start),
            icon: _running ? Icons.stop_rounded : Icons.play_arrow_rounded,
            child: Text(
              _running || _saving ? s.logBreathing : s.startBreathing,
            ),
          ),
          if (!_running)
            FutureBuilder<Json>(
              future: _total,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const SizedBox.shrink();
                }
                return Text(
                  snap.hasError
                      ? s.totalUnavailable
                      : s.breathingTotal(snap.data?['seconds'] ?? 0),
                  style: theme.bodySmall?.copyWith(color: inkSecondary),
                  textAlign: TextAlign.center,
                );
              },
            ),
        ]),
      ),
    );
  }
}

class _ShredderPage extends StatefulWidget {
  const _ShredderPage({required this.api});

  final HeartNoteApi api;

  @override
  State<_ShredderPage> createState() => _ShredderPageState();
}

class _ShredderPageState extends State<_ShredderPage> {
  final _draft = TextEditingController();
  bool _busy = false;
  bool _submitted = false;
  bool _resonated = false;
  Json? _quote;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _loadQuote({required bool submit}) async {
    final value = _draft.text.trim();
    if (_busy || (submit && value.isEmpty)) return;
    if (submit) FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _busy = true);
    await runAction(context, () async {
      final data = submit
          ? await widget.api.request(
              '/relax/shreds',
              method: 'POST',
              body: {'content': value},
            )
          : await widget.api.request(
              Uri(
                path: '/relax/quotes',
                queryParameters: {'exclude': '${_quote?['id'] ?? ''}'},
              ).toString(),
            );
      if (!mounted) return;
      if (submit) _draft.clear();
      setState(() {
        _submitted = true;
        _quote = data is Json && data['quote_content'] != null ? data : null;
        _resonated = false;
      });
    });
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _resonate() async {
    final quoteId = _quote?['id'];
    if (_busy || _resonated || quoteId == null) return;
    setState(() => _busy = true);
    await runAction(context, () async {
      await widget.api.request(
        '/relax/quotes/$quoteId/resonance',
        method: 'PUT',
      );
      if (mounted) setState(() => _resonated = true);
    });
    if (mounted) setState(() => _busy = false);
  }

  void _writeAnother() {
    setState(() {
      _submitted = false;
      _quote = null;
      _resonated = false;
    });
  }

  List<Widget> _editor(AppLocalizations s, TextTheme theme) => [
    Board(
      borderRadius: Radii.xl,
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _draft,
            minLines: 7,
            maxLines: 11,
            maxLength: 3000,
            enabled: !_busy,
            textAlignVertical: TextAlignVertical.top,
            decoration: InputDecoration(
              labelText: s.writeWorry,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: Space.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: inkSecondary,
                size: 16,
              ),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Text(
                  s.shredPrivacy,
                  style: theme.bodySmall?.copyWith(color: inkSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    ValueListenableBuilder<TextEditingValue>(
      valueListenable: _draft,
      builder: (context, value, _) => ActionButton(
        loading: _busy,
        onPressed: _busy || value.text.trim().isEmpty
            ? null
            : () => _loadQuote(submit: true),
        icon: Icons.auto_delete_outlined,
        child: Text(s.shred),
      ),
    ),
  ];

  List<Widget> _result(AppLocalizations s, TextTheme theme) {
    final quote = _quote;
    return [
      Board(
        borderRadius: Radii.xl,
        padding: const EdgeInsets.all(Space.xl),
        color: claySoft,
        borderColor: clayBorder,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              quote == null
                  ? Icons.check_circle_outline_rounded
                  : Icons.format_quote_rounded,
              size: 30,
              color: clayHover,
            ),
            const SizedBox(height: Space.sm),
            Semantics(
              header: true,
              child: Text(
                quote == null ? s.worryCleared : s.warmQuote,
                textAlign: TextAlign.center,
                style: theme.titleLarge,
              ),
            ),
            if (quote != null) ...[
              const SizedBox(height: Space.md),
              Text(
                '${quote['quote_content'] ?? ''}',
                textAlign: TextAlign.center,
                style: theme.headlineSmall,
              ),
              if (quote['author_tag'] != null) ...[
                const SizedBox(height: Space.xs),
                Text(
                  '— ${quote['author_tag']}',
                  textAlign: TextAlign.center,
                  style: theme.bodySmall?.copyWith(color: inkSecondary),
                ),
              ],
              const SizedBox(height: Space.lg),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: Space.xs,
                runSpacing: Space.xs,
                children: [
                  OutlinedButton.icon(
                    onPressed: _busy ? null : () => _loadQuote(submit: false),
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: Text(s.newQuote),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy || _resonated || quote['id'] == null
                        ? null
                        : _resonate,
                    icon: Icon(
                      _resonated
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 17,
                    ),
                    label: Text(_resonated ? s.resonated : s.resonate),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      OutlinedButton(
        onPressed: _busy ? null : _writeAnother,
        child: Text(s.writeAnotherWorry),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(s.shredder)),
      body: KeyedSubtree(
        key: ValueKey(_submitted),
        child: contentList(_submitted ? _result(s, theme) : _editor(s, theme)),
      ),
    );
  }
}
