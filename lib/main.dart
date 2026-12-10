import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import 'api.dart';
import 'l10n/app_localizations.dart';
import 'relax.dart';
import 'strings.dart';
import 'ui.dart';
import 'wellness.dart';

void main() => runApp(const HeartNote());

class HeartNote extends StatefulWidget {
  const HeartNote({super.key, this.api});
  final HeartNoteApi? api;
  @override
  State<HeartNote> createState() => _HeartNoteState();
}

class _HeartNoteState extends State<HeartNote> {
  late final HeartNoteApi api = widget.api ?? HeartNoteApi();
  final navigator = GlobalKey<NavigatorState>();
  Json? profile;
  Json features = {};
  Json copy = {};
  Json copyByLocale = {};
  int tab = 0;
  int revision = 0;
  final mentorSearchInput = TextEditingController();
  String mentorSearch = '';
  String mentorStatus = 'ALL';
  String mentorCategory = 'ALL';
  String mentorTimeRange = 'ALL';
  String mentorSortBy = 'LATEST';

  final replySearchInput = TextEditingController();
  String replySearch = '';
  String replyStatus = 'ALL';
  String replyTimeRange = 'ALL';
  String replyRatingFilter = 'ALL';

  final userSearchInput = TextEditingController();
  String userSearch = '';
  String userStatus = 'ALL';
  String userCategory = 'ALL';
  String userTimeRange = 'ALL';
  String userSortBy = 'LATEST';

  final mentorDirSearchInput = TextEditingController();
  String mentorDirSearch = '';
  String mentorDirAccepting = 'ALL';
  String mentorDirSortBy = 'DEFAULT';

  Locale? preferredLanguage;
  int languageRevision = 0;

  Locale get language =>
      preferredLanguage ??
      Locale(
        WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'en'
            ? 'en'
            : 'zh',
      );

  AppLocalizations get s => lookupAppLocalizations(language);

  Future<void> loadLanguage() async {
    final currentRevision = languageRevision;
    try {
      final code = await SharedPreferencesAsync().getString(
        'heartnote.language',
      );
      if (mounted &&
          currentRevision == languageRevision &&
          (code == 'en' || code == 'zh')) {
        setState(() => preferredLanguage = Locale(code!));
      }
    } catch (_) {
      // Ignore unavailable platform storage in headless test environments.
    }
  }

  Future<void> setLanguage(String code) async {
    languageRevision++;
    setState(() => preferredLanguage = Locale(code));
    try {
      await SharedPreferencesAsync().setString('heartnote.language', code);
    } catch (_) {
      // Ignore unavailable platform storage in headless test environments.
    }
  }

  @override
  void initState() {
    super.initState();
    api.onExpired = clearSession;
    unawaited(loadLanguage());
    unawaited(bootstrap());
  }

  Future<void> bootstrap() async {
    try {
      final data = await api.object('/bootstrap');
      if (!mounted) return;
      setState(() {
        features = data['features'] is Json ? data['features'] as Json : {};
        copy = data['copy'] is Json ? data['copy'] as Json : {};
        copyByLocale = data['copyByLocale'] is Json
            ? data['copyByLocale'] as Json
            : {};
      });
    } on ApiFailure {
      // Password sign-in reports connectivity errors independently.
    }
  }

  @override
  void dispose() {
    if (widget.api == null) api.close();
    mentorSearchInput.dispose();
    replySearchInput.dispose();
    userSearchInput.dispose();
    mentorDirSearchInput.dispose();
    super.dispose();
  }

  String text(String key, String fallback) {
    final english = language.languageCode == 'en';
    final localized = copyByLocale[english ? 'en-US' : 'zh-CN'];
    final value = localized is Json
        ? localized[key]
        : (english ? null : copy[key]);
    return value is String && value.trim().isNotEmpty ? value : fallback;
  }

  /// 登录时根据账号类型（USER / MENTOR）直接进入对应端，不再需要登录后手动切端
  Future<void> login(String phone, String password) async {
    final result = await api.object(
      '/auth/login',
      method: 'POST',
      body: {'phone': phone, 'password': password, 'platform': devicePlatform},
    );
    if (!mounted) return;
    api.token = result['accessToken'] as String;
    var resolvedProfile = result['profile'] as Json;
    final isMentorAccount =
        resolvedProfile['userType'] == 'MENTOR' ||
        enabled(resolvedProfile['canSwitchIdentity']);
    if (isMentorAccount &&
        resolvedProfile['identity'] != 'MENTOR' &&
        enabled(resolvedProfile['canSwitchIdentity'])) {
      try {
        resolvedProfile = await api.object(
          '/me/identity',
          method: 'PUT',
          body: {'identity': 'MENTOR'},
        );
      } on ApiFailure {
        // Fallback to server-issued profile if mentor role is disabled.
      }
    }
    if (!mounted) return;
    setState(() {
      profile = resolvedProfile;
      tab = 0;
    });
    unawaited(bootstrap());
  }

  void clearSession() {
    if (!mounted) return;
    api.token = null;
    navigator.currentState?.popUntil((route) => route.isFirst);
    setState(() {
      profile = null;
      tab = 0;
      mentorSearchInput.clear();
      mentorSearch = '';
      mentorStatus = 'ALL';
      mentorCategory = 'ALL';
      mentorTimeRange = 'ALL';
      mentorSortBy = 'LATEST';
      replySearchInput.clear();
      replySearch = '';
      replyStatus = 'ALL';
      replyTimeRange = 'ALL';
      replyRatingFilter = 'ALL';
      userSearchInput.clear();
      userSearch = '';
      userStatus = 'ALL';
      userCategory = 'ALL';
      userTimeRange = 'ALL';
      userSortBy = 'LATEST';
      mentorDirSearchInput.clear();
      mentorDirSearch = '';
      mentorDirAccepting = 'ALL';
      mentorDirSortBy = 'DEFAULT';
    });
  }

  void refresh() => setState(() => revision++);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.brand,
      locale: language,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: buildFlatTheme(),
      navigatorKey: navigator,
      home: profile == null
          ? LoginPage(
              login: login,
              title: text('auth_brand_title', s.brand),
              slogan: text('auth_welcome_slogan', s.welcome),
              privacyNotice: text('auth_privacy_desc', ''),
              onLanguageChanged: setLanguage,
            )
          : signedIn(),
    );
  }

  Widget signedIn() {
    final mentor =
        profile!['identity'] == 'MENTOR' ||
        (profile!['userType'] == 'MENTOR' &&
            enabled(profile!['canSwitchIdentity']));
    final tabs =
        <
          ({
            String label,
            String title,
            IconData icon,
            IconData selectedIcon,
            Widget body,
          })
        >[
          if (mentor) ...[
            (
              label: s.topicPool,
              title: text('mentor_pool_title', s.listen),
              icon: Icons.inbox_outlined,
              selectedIcon: Icons.inbox,
              body: topicList(true),
            ),
            (
              label: s.replies,
              title: text('mentor_records_title', s.replies),
              icon: Icons.history_outlined,
              selectedIcon: Icons.history,
              body: records(),
            ),
          ] else ...[
            (
              label: s.topics,
              title: s.topics,
              icon: Icons.chat_bubble_outline,
              selectedIcon: Icons.chat_bubble,
              body: topicList(false),
            ),
            if (enabled(profile!['canViewMentors']))
              (
                label: s.mentors,
                title: text('mentor_tab_title', s.listeningMentors),
                icon: Icons.people_outline,
                selectedIcon: Icons.people,
                body: mentorDirectory(),
              ),
            if (enabled(features['relax_module_enabled']))
              (
                label: s.relax,
                title: text('relax_tab_title', s.relax),
                icon: Icons.spa_outlined,
                selectedIcon: Icons.spa,
                body: RelaxPage(
                  api: api,
                  features: features,
                  description: text('relax_tab_desc', ''),
                ),
              ),
          ],
          (
            label: mentor ? s.mentorCenter : s.myAccount,
            title: mentor
                ? text('mentor_center_title', s.mentorCenter)
                : text('user_profile_title', s.myAccount),
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            body: account(mentor),
          ),
        ];
    final selected = tab < tabs.length ? tab : 0;
    final activeTab = tabs[selected];
    final brand = mentor ? s.mentorBrand : text('user_home_title', s.brand);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = isWideScreen(constraints.maxWidth);
        final expandedRail = isDesktopExpanded(constraints.maxWidth);
        final showCompose = !mentor && selected == 0;
        final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
        final body = KeyedSubtree(
          key: ValueKey((mentor, selected, revision)),
          child: activeTab.body,
        );
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const WaxSealMark(size: 30),
                const SizedBox(width: Space.xs),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: brand,
                      children: [
                        if (activeTab.title.isNotEmpty &&
                            activeTab.title != brand)
                          TextSpan(
                            text: '  /  ${activeTab.title}',
                            style: const TextStyle(
                              color: inkSecondary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              if (wide && showCompose)
                ActionButton(
                  compact: true,
                  icon: Icons.edit_outlined,
                  onPressed: () => openCompose(context),
                  child: Text(s.writeNote),
                ),
              IconButton(
                tooltip: s.notifications,
                icon: const Icon(Icons.notifications_none_rounded),
                onPressed: () => openNotifications(context),
              ),
              LanguagePicker(onChanged: setLanguage),
              const SizedBox(width: Space.xxs),
            ],
          ),
          body: wide
              ? Row(
                  children: [
                    NavigationRail(
                      extended: expandedRail,
                      minExtendedWidth: 208,
                      selectedIndex: selected,
                      labelType: expandedRail
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.all,
                      onDestinationSelected: (index) =>
                          setState(() => tab = index),
                      destinations: tabs
                          .map(
                            (t) => NavigationRailDestination(
                              icon: Icon(t.icon),
                              selectedIcon: Icon(t.selectedIcon),
                              label: Text(t.label),
                            ),
                          )
                          .toList(),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: body),
                  ],
                )
              : body,
          floatingActionButton: !wide && showCompose && !keyboardOpen
              ? ActionButton(
                  floating: true,
                  icon: Icons.edit_outlined,
                  onPressed: () => openCompose(context),
                  child: Text(s.writeNote),
                )
              : null,
          bottomNavigationBar: wide || keyboardOpen
              ? null
              : DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: hairline)),
                  ),
                  child: NavigationBar(
                    selectedIndex: selected,
                    onDestinationSelected: (index) =>
                        setState(() => tab = index),
                    destinations: tabs
                        .map(
                          (t) => NavigationDestination(
                            icon: Icon(t.icon),
                            selectedIcon: Icon(t.selectedIcon),
                            label: t.label,
                          ),
                        )
                        .toList(),
                  ),
                ),
        );
      },
    );
  }

  Future<void> openNotifications(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => _NotificationsPage(api: api)),
    );
  }

  Future<void> openCompose(BuildContext context) async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ComposePage(api: api, copyText: text),
      ),
    );
    if (mounted && created == true) refresh();
  }

  List<ActiveFilterChip> _activePoolFilterChips() => [
    if (mentorCategory != 'ALL')
      ActiveFilterChip(
        label: categoryLabels(s)[mentorCategory] ?? mentorCategory,
        onRemove: () => setState(() => mentorCategory = 'ALL'),
      ),
    if (mentorTimeRange != 'ALL')
      ActiveFilterChip(
        label: switch (mentorTimeRange) {
          'TODAY' => s.timeToday,
          '3D' => s.time3d,
          '7D' => s.time7d,
          '30D' => s.time30d,
          _ => mentorTimeRange,
        },
        onRemove: () => setState(() => mentorTimeRange = 'ALL'),
      ),
    if (mentorSortBy != 'LATEST')
      ActiveFilterChip(
        label: switch (mentorSortBy) {
          'EARLIEST' => s.sortEarliest,
          'URGENT' => s.sortUrgent,
          _ => mentorSortBy,
        },
        onRemove: () => setState(() => mentorSortBy = 'LATEST'),
      ),
  ];

  List<ActiveFilterChip> _activeReplyFilterChips() => [
    if (replyTimeRange != 'ALL')
      ActiveFilterChip(
        label: switch (replyTimeRange) {
          'TODAY' => s.timeToday,
          '7D' => s.time7d,
          '30D' => s.time30d,
          _ => replyTimeRange,
        },
        onRemove: () => setState(() => replyTimeRange = 'ALL'),
      ),
    if (replyRatingFilter != 'ALL')
      ActiveFilterChip(
        label: switch (replyRatingFilter) {
          'RATED' => s.ratingRated,
          'UNRATED' => s.ratingUnrated,
          'HIGH' => s.ratingHigh,
          'LOW' => s.ratingLow,
          _ => replyRatingFilter,
        },
        onRemove: () => setState(() => replyRatingFilter = 'ALL'),
      ),
  ];

  List<ActiveFilterChip> _activeUserFilterChips() => [
    if (userCategory != 'ALL')
      ActiveFilterChip(
        label: categoryLabels(s)[userCategory] ?? userCategory,
        onRemove: () => setState(() => userCategory = 'ALL'),
      ),
    if (userTimeRange != 'ALL')
      ActiveFilterChip(
        label: switch (userTimeRange) {
          'TODAY' => s.timeToday,
          '7D' => s.time7d,
          '30D' => s.time30d,
          _ => userTimeRange,
        },
        onRemove: () => setState(() => userTimeRange = 'ALL'),
      ),
    if (userSortBy != 'LATEST')
      ActiveFilterChip(
        label: s.sortEarliest,
        onRemove: () => setState(() => userSortBy = 'LATEST'),
      ),
  ];

  List<ActiveFilterChip> _activeMentorDirFilterChips() => [
    if (mentorDirSortBy != 'DEFAULT')
      ActiveFilterChip(
        label: s.sortReplies,
        onRemove: () => setState(() => mentorDirSortBy = 'DEFAULT'),
      ),
  ];

  Future<void> _openMentorPoolFilterSheet(BuildContext sheetHost) async {
    final result = await showFilterBottomSheet(
      context: sheetHost,
      title: s.filterTitle,
      resetLabel: s.reset,
      confirmLabel: s.confirmFilter,
      initialValues: {
        'category': mentorCategory,
        'status': mentorStatus,
        'timeRange': mentorTimeRange,
        'sortBy': mentorSortBy,
      },
      groups: [
        FilterSheetGroup(
          key: 'category',
          title: s.filterLabelCategory,
          defaultValue: 'ALL',
          options: [
            ('ALL', s.allCategories),
            for (final entry in categoryLabels(s).entries)
              (entry.key, entry.value),
          ],
        ),
        FilterSheetGroup(
          key: 'status',
          title: s.filterLabelStatus,
          defaultValue: 'ALL',
          options: [
            ('ALL', s.poolAll),
            ('WAIT_FIRST', s.waitingReply),
            ('HAS_FOLLOWUP', s.newFollowUp),
          ],
        ),
        FilterSheetGroup(
          key: 'timeRange',
          title: s.filterLabelTime,
          defaultValue: 'ALL',
          options: [
            ('ALL', s.timeAll),
            ('TODAY', s.timeToday),
            ('3D', s.time3d),
            ('7D', s.time7d),
            ('30D', s.time30d),
          ],
        ),
        FilterSheetGroup(
          key: 'sortBy',
          title: s.filterLabelSort,
          defaultValue: 'LATEST',
          options: [
            ('LATEST', s.sortActive),
            ('EARLIEST', s.sortEarliest),
            ('URGENT', s.sortUrgent),
          ],
        ),
      ],
    );
    if (result != null && mounted) {
      setState(() {
        mentorSearch = mentorSearchInput.text.trim();
        mentorCategory = result['category'] ?? 'ALL';
        mentorStatus = result['status'] ?? 'ALL';
        mentorTimeRange = result['timeRange'] ?? 'ALL';
        mentorSortBy = result['sortBy'] ?? 'LATEST';
      });
    }
  }

  Future<void> _openUserTopicFilterSheet(BuildContext sheetHost) async {
    final result = await showFilterBottomSheet(
      context: sheetHost,
      title: s.filterTitle,
      resetLabel: s.reset,
      confirmLabel: s.confirmFilter,
      initialValues: {
        'category': userCategory,
        'status': userStatus,
        'timeRange': userTimeRange,
        'sortBy': userSortBy,
      },
      groups: [
        FilterSheetGroup(
          key: 'category',
          title: s.filterLabelCategory,
          defaultValue: 'ALL',
          options: [
            ('ALL', s.allCategories),
            for (final entry in categoryLabels(s).entries)
              (entry.key, entry.value),
          ],
        ),
        FilterSheetGroup(
          key: 'status',
          title: s.filterLabelStatus,
          defaultValue: 'ALL',
          options: [
            ('ALL', s.allStatusLabel),
            ('OPEN', s.waitingReply),
            ('REPLIED', s.replied),
            ('HAS_FOLLOWUP', s.followUpShort),
            ('PRIVATE', s.privateSeal),
            ('CLOSED', s.closedState),
          ],
        ),
        FilterSheetGroup(
          key: 'timeRange',
          title: s.filterLabelTime,
          defaultValue: 'ALL',
          options: [
            ('ALL', s.timeAll),
            ('TODAY', s.timeToday),
            ('7D', s.time7d),
            ('30D', s.time30d),
          ],
        ),
        FilterSheetGroup(
          key: 'sortBy',
          title: s.filterLabelSort,
          defaultValue: 'LATEST',
          options: [('LATEST', s.sortLatest), ('EARLIEST', s.sortEarliest)],
        ),
      ],
    );
    if (result != null && mounted) {
      setState(() {
        userSearch = userSearchInput.text.trim();
        userCategory = result['category'] ?? 'ALL';
        userStatus = result['status'] ?? 'ALL';
        userTimeRange = result['timeRange'] ?? 'ALL';
        userSortBy = result['sortBy'] ?? 'LATEST';
      });
    }
  }

  Future<void> _openReplyFilterSheet(BuildContext sheetHost) async {
    final result = await showFilterBottomSheet(
      context: sheetHost,
      title: s.filterTitle,
      resetLabel: s.reset,
      confirmLabel: s.confirmFilter,
      initialValues: {
        'status': replyStatus,
        'timeRange': replyTimeRange,
        'ratingFilter': replyRatingFilter,
      },
      groups: [
        FilterSheetGroup(
          key: 'status',
          title: s.filterLabelStatus,
          defaultValue: 'ALL',
          options: [
            ('ALL', s.allStatusLabel),
            ('PENDING', s.pendingReview),
            ('APPROVED', s.approved),
            ('REJECTED', s.rejected),
          ],
        ),
        FilterSheetGroup(
          key: 'timeRange',
          title: s.filterLabelTime,
          defaultValue: 'ALL',
          options: [
            ('ALL', s.timeAll),
            ('TODAY', s.timeToday),
            ('7D', s.time7d),
            ('30D', s.time30d),
          ],
        ),
        FilterSheetGroup(
          key: 'ratingFilter',
          title: s.filterLabelRating,
          defaultValue: 'ALL',
          options: [
            ('ALL', s.ratingAll),
            ('RATED', s.ratingRated),
            ('UNRATED', s.ratingUnrated),
            ('HIGH', s.ratingHigh),
            ('LOW', s.ratingLow),
          ],
        ),
      ],
    );
    if (result != null && mounted) {
      setState(() {
        replySearch = replySearchInput.text.trim();
        replyStatus = result['status'] ?? 'ALL';
        replyTimeRange = result['timeRange'] ?? 'ALL';
        replyRatingFilter = result['ratingFilter'] ?? 'ALL';
      });
    }
  }

  Future<void> _openMentorDirFilterSheet(BuildContext sheetHost) async {
    final result = await showFilterBottomSheet(
      context: sheetHost,
      title: s.filterTitle,
      resetLabel: s.reset,
      confirmLabel: s.confirmFilter,
      initialValues: {
        'accepting': mentorDirAccepting,
        'sortBy': mentorDirSortBy,
      },
      groups: [
        FilterSheetGroup(
          key: 'accepting',
          title: s.filterLabelStatus,
          defaultValue: 'ALL',
          options: [
            ('ALL', s.allStatusLabel),
            ('OPEN', s.acceptingOpen),
            ('PAUSED', s.acceptingPaused),
          ],
        ),
        FilterSheetGroup(
          key: 'sortBy',
          title: s.filterLabelSort,
          defaultValue: 'DEFAULT',
          options: [('DEFAULT', s.sortRating), ('REPLIES', s.sortReplies)],
        ),
      ],
    );
    if (result != null && mounted) {
      setState(() {
        mentorDirSearch = mentorDirSearchInput.text.trim();
        mentorDirAccepting = result['accepting'] ?? 'ALL';
        mentorDirSortBy = result['sortBy'] ?? 'DEFAULT';
      });
    }
  }

  Widget topicList(bool mentor) {
    final slogan = text('user_home_slogan', '');
    final poolFilterChips = mentor
        ? _activePoolFilterChips()
        : const <ActiveFilterChip>[];
    final userFilterChips = mentor
        ? const <ActiveFilterChip>[]
        : _activeUserFilterChips();
    return RemoteList(
      load: api.list,
      path: mentor
          ? Uri(
              path: '/mentor/topics',
              queryParameters: {
                if (mentorSearch.isNotEmpty) 'q': mentorSearch,
                'status': mentorStatus,
                if (mentorCategory != 'ALL') 'category': mentorCategory,
                if (mentorTimeRange != 'ALL') 'timeRange': mentorTimeRange,
                if (mentorSortBy != 'LATEST') 'sortBy': mentorSortBy,
              },
            ).toString()
          : Uri(
              path: '/topics',
              queryParameters: {
                if (userSearch.isNotEmpty) 'q': userSearch,
                if (userStatus != 'ALL') 'status': userStatus,
                if (userCategory != 'ALL') 'category': userCategory,
                if (userTimeRange != 'ALL') 'timeRange': userTimeRange,
                if (userSortBy != 'LATEST') 'sortBy': userSortBy,
              },
            ).toString(),
      paged: true,
      reserveComposeSpace: !mentor,
      empty: mentor ? s.emptyPool : text('user_home_empty_desc', s.emptyTopics),
      emptyIcon: mentor ? Icons.inbox_outlined : Icons.chat_bubble_outline,
      header: Builder(
        builder: (headerContext) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!mentor && slogan.isNotEmpty) CopyNote(slogan),
            if (!mentor && enabled(features['mood_checkin_enabled']))
              MoodCheckin(api: api),
            if (mentor)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: ListFilterToolbar(
                  searchController: mentorSearchInput,
                  searchHint: s.poolSearch,
                  onSearch: searchMentorTopics,
                  onRefresh: refresh,
                  refreshLabel: s.poolRefresh,
                  filterLabel: s.filter,
                  activeFilters: poolFilterChips,
                  onOpenFilter: () => _openMentorPoolFilterSheet(headerContext),
                  statusOptions: [
                    ('ALL', s.poolAll),
                    ('WAIT_FIRST', s.waitingReply),
                    ('HAS_FOLLOWUP', s.newFollowUp),
                  ],
                  selectedStatus: mentorStatus,
                  onSelectStatus: (value) => searchMentorTopics(status: value),
                  clearLabel: s.clear,
                  onClearFilters: resetMentorPoolFilters,
                  footerNote: text('mentor_pool_desc', s.poolVisibility),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: ListFilterToolbar(
                  searchController: userSearchInput,
                  searchHint: s.topicSearch,
                  onSearch: searchUserTopics,
                  onRefresh: refresh,
                  refreshLabel: s.poolRefresh,
                  filterLabel: s.filter,
                  activeFilters: userFilterChips,
                  onOpenFilter: () => _openUserTopicFilterSheet(headerContext),
                  statusOptions: [
                    ('ALL', s.allStatus),
                    ('OPEN', s.waitingReply),
                    ('REPLIED', s.replied),
                    ('HAS_FOLLOWUP', s.newFollowUp),
                    ('CLOSED', s.closedState),
                    ('PRIVATE', s.privateSeal),
                  ],
                  selectedStatus: userStatus,
                  onSelectStatus: (value) => searchUserTopics(status: value),
                  clearLabel: s.clear,
                  onClearFilters: resetUserTopicFilters,
                ),
              ),
          ],
        ),
      ),
      item: (row) => Builder(
        builder: (context) {
          final cat = categoryLabels(s)[row['category_code']];
          final preview = row['content']?.toString().trim() ?? '';
          final st = row['topic_status'];
          return Board(
            accentColor: st == 'HAS_FOLLOWUP' ? clay : null,
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TopicPage(
                    api: api,
                    copyText: text,
                    id: row['id'] as String,
                    mentor: mentor,
                    canAccept:
                        enabled(profile!['canAccept']) &&
                        profile!['workStatus'] == 'ACCEPTING',
                    minimum:
                        int.tryParse('${features['min_reply_words']}') ?? 80,
                  ),
                ),
              );
              if (mounted) refresh();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${row['title']}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: Space.xs),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: inkMuted,
                    ),
                  ],
                ),
                if (preview.isNotEmpty) ...[
                  const SizedBox(height: Space.xxs),
                  Text(
                    preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: Space.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (mentor && row['anonymous_code_snapshot'] != null)
                            FlatTag(
                              '${row['anonymous_code_snapshot']}',
                              background: claySoft,
                              foreground: clay,
                              icon: Icons.person_outline,
                            ),
                          if (cat != null) FlatTag(cat),
                          statusTag(s, row['topic_status']),
                          if (row['visibility_mode'] == 'SELF_SEALED')
                            FlatTag(
                              s.privateSeal,
                              background: claySoft,
                              foreground: clay,
                              icon: Icons.lock_outline,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Space.xs),
                    Text(
                      relativeTime(s, row['created_at']),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void searchMentorTopics({String? status}) => setState(() {
    mentorSearch = mentorSearchInput.text.trim();
    if (status != null) mentorStatus = status;
  });

  void resetMentorPoolFilters() => setState(() {
    mentorSearchInput.clear();
    mentorSearch = '';
    mentorCategory = 'ALL';
    mentorTimeRange = 'ALL';
    mentorSortBy = 'LATEST';
  });

  void searchMentorReplies({String? status}) => setState(() {
    replySearch = replySearchInput.text.trim();
    if (status != null) replyStatus = status;
  });

  void resetMentorReplyFilters() => setState(() {
    replySearchInput.clear();
    replySearch = '';
    replyTimeRange = 'ALL';
    replyRatingFilter = 'ALL';
  });

  void searchUserTopics({String? status}) => setState(() {
    userSearch = userSearchInput.text.trim();
    if (status != null) userStatus = status;
  });

  void resetUserTopicFilters() => setState(() {
    userSearchInput.clear();
    userSearch = '';
    userCategory = 'ALL';
    userTimeRange = 'ALL';
    userSortBy = 'LATEST';
  });

  void searchMentors({String? accepting}) => setState(() {
    mentorDirSearch = mentorDirSearchInput.text.trim();
    if (accepting != null) mentorDirAccepting = accepting;
  });

  void resetMentorDirFilters() => setState(() {
    mentorDirSearchInput.clear();
    mentorDirSearch = '';
    mentorDirSortBy = 'DEFAULT';
  });

  Widget records() {
    final replyFilterChips = _activeReplyFilterChips();
    return RemoteList(
      load: api.list,
      path: Uri(
        path: '/mentor/replies',
        queryParameters: {
          if (replySearch.isNotEmpty) 'q': replySearch,
          if (replyStatus != 'ALL') 'status': replyStatus,
          if (replyTimeRange != 'ALL') 'timeRange': replyTimeRange,
          if (replyRatingFilter != 'ALL') 'ratingFilter': replyRatingFilter,
        },
      ).toString(),
      paged: true,
      empty: s.noReplies,
      emptyIcon: Icons.history_outlined,
      header: Builder(
        builder: (headerContext) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: ListFilterToolbar(
                searchController: replySearchInput,
                searchHint: s.replySearch,
                onSearch: searchMentorReplies,
                onRefresh: refresh,
                refreshLabel: s.poolRefresh,
                filterLabel: s.filter,
                activeFilters: replyFilterChips,
                onOpenFilter: () => _openReplyFilterSheet(headerContext),
                statusOptions: [
                  ('ALL', s.allStatus),
                  ('REJECTED', s.rejected),
                  ('PENDING', s.pendingReview),
                  ('APPROVED', s.approved),
                ],
                selectedStatus: replyStatus,
                onSelectStatus: (value) => searchMentorReplies(status: value),
                clearLabel: s.clear,
                onClearFilters: resetMentorReplyFilters,
                footerNote: text('mentor_records_desc', ''),
              ),
            ),
          ],
        ),
      ),
      item: (row) {
        final rejected = row['review_status'] == 'REJECTED';
        final approved = row['review_status'] == 'APPROVED';
        final rating = row['user_rating_score'];
        return Board(
          accentColor: rejected
              ? dangerColor
              : approved
              ? successColor
              : clay,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(
                horizontal: 2,
                vertical: 4,
              ),
              childrenPadding: const EdgeInsets.fromLTRB(2, 4, 2, 12),
              title: Text(
                '${row['topic_title_snapshot']}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: Space.xs),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    statusTag(s, row['review_status']),
                    if (rating != null)
                      FlatTag(
                        s.stars(rating),
                        background: claySoft,
                        foreground: clay,
                        icon: Icons.star_rounded,
                      ),
                    Text(
                      relativeTime(s, row['created_at']),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              children: [
                const Divider(height: 1),
                const SizedBox(height: Space.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${row['content']}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                if (row['review_remark'] != null &&
                    row['review_remark'].toString().isNotEmpty) ...[
                  const SizedBox(height: Space.sm),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(Space.sm),
                    decoration: BoxDecoration(
                      color: rejected ? dangerSoft : paper,
                      borderRadius: BorderRadius.circular(Radii.sm),
                      border: Border.all(
                        color: rejected ? dangerBorder : hairline,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          rejected
                              ? Icons.error_outline_rounded
                              : Icons.info_outline_rounded,
                          size: 16,
                          color: rejected ? dangerColor : inkSecondary,
                        ),
                        const SizedBox(width: Space.xs),
                        Expanded(
                          child: Text(
                            '${row['review_remark']}',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: rejected ? dangerColor : inkSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (rejected &&
                    enabled(profile!['canAccept']) &&
                    profile!['workStatus'] == 'ACCEPTING') ...[
                  const SizedBox(height: Space.sm),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Builder(
                      builder: (context) => ActionButton(
                        compact: true,
                        icon: Icons.edit_outlined,
                        onPressed: () async {
                          final value = await askText(
                            context,
                            s.editReply,
                            10000,
                            initialText: row['content'] as String,
                          );
                          if (value == null || !context.mounted) return;
                          await runAction(context, () async {
                            await api.request(
                              '/mentor/replies/${row['id']}',
                              method: 'PUT',
                              body: {'content': value},
                            );
                            if (mounted) refresh();
                          });
                        },
                        child: Text(s.resubmitReply),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget mentorDirectory() {
    final mentorFilterChips = _activeMentorDirFilterChips();
    return RemoteList(
      load: api.list,
      path: Uri(
        path: '/mentors',
        queryParameters: {
          if (mentorDirSearch.isNotEmpty) 'q': mentorDirSearch,
          if (mentorDirAccepting != 'ALL') 'accepting': mentorDirAccepting,
          if (mentorDirSortBy != 'DEFAULT') 'sortBy': mentorDirSortBy,
        },
      ).toString(),
      empty: s.noMentors,
      emptyIcon: Icons.people_outline,
      header: Builder(
        builder: (headerContext) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: ListFilterToolbar(
                searchController: mentorDirSearchInput,
                searchHint: s.mentorSearch,
                onSearch: searchMentors,
                onRefresh: refresh,
                refreshLabel: s.poolRefresh,
                filterLabel: s.filter,
                activeFilters: mentorFilterChips,
                onOpenFilter: () => _openMentorDirFilterSheet(headerContext),
                statusOptions: [
                  ('ALL', s.allStatus),
                  ('OPEN', s.acceptingOpen),
                  ('PAUSED', s.acceptingPaused),
                ],
                selectedStatus: mentorDirAccepting,
                onSelectStatus: (value) => searchMentors(accepting: value),
                clearLabel: s.clear,
                onClearFilters: resetMentorDirFilters,
                footerNote: text('mentor_tab_desc', ''),
              ),
            ),
          ],
        ),
      ),
      item: (row) {
        final name = '${row['display_name'] ?? ''}';
        final initial = name.isNotEmpty
            ? name.substring(0, 1)
            : s.mentorFallbackInitial;
        final specialtiesRaw = row['specialties']?.toString().trim() ?? '';
        final specialties = specialtiesRaw
            .split(RegExp(r'[,，、/]'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        final accepting = row['work_status'] == 'ACCEPTING';
        final replyCount = row['approved_reply_count'];
        return Board(
          accentColor: accepting ? clay : null,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AvatarBadge(initial, size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: accepting ? successColor : inkMuted,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: Space.xs),
                        FlatTag(
                          s.stars(row['rating_score'] ?? '—'),
                          background: claySoft,
                          foreground: clay,
                          icon: Icons.star_rounded,
                        ),
                      ],
                    ),
                    if (row['title'] != null &&
                        row['title'].toString().trim().isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        '${row['title']}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: clay,
                        ),
                      ),
                    ],
                    if (specialties.isNotEmpty) ...[
                      const SizedBox(height: Space.xs),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final item in specialties) FlatTag(item),
                        ],
                      ),
                    ],
                    if (row['bio'] != null &&
                        row['bio'].toString().trim().isNotEmpty) ...[
                      const SizedBox(height: Space.sm),
                      Text(
                        '${row['bio']}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                    if (replyCount != null) ...[
                      const SizedBox(height: Space.sm),
                      const Divider(height: 1),
                      const SizedBox(height: Space.xs),
                      Row(
                        children: [
                          FlatTag(
                            accepting ? s.acceptingOpen : s.acceptingPaused,
                            background: accepting ? successSoft : subtle,
                            foreground: accepting ? successColor : inkMuted,
                          ),
                          const Spacer(),
                          Text(
                            '${s.replies} · $replyCount',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 个人中心 / 导师中心（已移除导师端「切换到用户端」功能，登录时按账号角色直接分流）
  Widget account(bool mentor) => Builder(
    builder: (context) {
      final nickname = '${profile!['nickname'] ?? ''}';
      final initial = nickname.isNotEmpty
          ? nickname.substring(0, 1)
          : s.userFallbackInitial;
      final accepting = profile!['workStatus'] == 'ACCEPTING';
      final description = mentor
          ? text('mentor_center_desc', '')
          : text('user_profile_desc', '');
      return contentList([
        Board(
          color: paper,
          padding: const EdgeInsets.all(Space.lg),
          child: Row(
            children: [
              AvatarBadge(initial, size: 54),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nickname,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: Space.xxs),
                    Text(
                      '${profile!['anonymousCode'] ?? ''}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: Space.xs),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              FlatTag(
                mentor ? s.mentorCenter : s.privateSeal,
                background: claySoft,
                foreground: clay,
              ),
            ],
          ),
        ),
        if (mentor)
          Board(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: Space.xs,
            ),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accepting ? successSoft : paper,
                  borderRadius: BorderRadius.circular(Radii.md),
                ),
                alignment: Alignment.center,
                child: Icon(
                  accepting
                      ? Icons.notifications_active_outlined
                      : Icons.bedtime_outlined,
                  size: 20,
                  color: accepting ? successColor : inkMuted,
                ),
              ),
              title: Text(
                s.takingTopics,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              value: accepting,
              onChanged: enabled(profile!['canAccept'])
                  ? (on) => runAction(context, () async {
                      await api.request(
                        '/mentor/work',
                        method: 'PUT',
                        body: {'status': on ? 'ACCEPTING' : 'RESTING'},
                      );
                      final data = await api.object('/me');
                      if (mounted) setState(() => profile = data);
                    })
                  : null,
            ),
          ),
        if (!mentor && enabled(features['time_capsule_enabled']))
          Board(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CapsulePage(api: api, copyText: text),
              ),
            ),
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
                    color: claySoft,
                    borderRadius: BorderRadius.circular(Radii.md),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.schedule_outlined,
                    color: clay,
                    size: 20,
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text('capsule_page_title', s.timeCapsule),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        text('capsule_page_desc', s.futureCaption),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: inkMuted),
              ],
            ),
          ),
        const SizedBox(height: Space.xs),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: dangerColor,
            side: const BorderSide(color: hairlineStrong),
          ),
          icon: const Icon(Icons.logout_rounded, size: 18),
          onPressed: () async {
            try {
              await api.request('/auth/logout', method: 'POST');
            } on ApiFailure {
              /* Clear the local session even when offline. */
            }
            clearSession();
          },
          label: Text(s.signOut),
        ),
      ]);
    },
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.login,
    required this.title,
    required this.slogan,
    required this.privacyNotice,
    required this.onLanguageChanged,
  });
  final Future<void> Function(String, String) login;
  final String title;
  final String slogan;
  final String privacyNotice;
  final ValueChanged<String> onLanguageChanged;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phone = TextEditingController();
  final password = TextEditingController();
  bool busy = false;
  bool obscurePassword = true;
  AppLocalizations get s => context.l10n;
  ApiFailure? failure;
  bool invalidInput = false;

  @override
  void dispose() {
    phone.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    if (!RegExp(r'^\+?[0-9]{8,19}$').hasMatch(phone.text.trim()) ||
        password.text.isEmpty) {
      setState(() {
        invalidInput = true;
        failure = null;
      });
      return;
    }
    setState(() {
      busy = true;
      failure = null;
      invalidInput = false;
    });
    try {
      await widget.login(phone.text.trim(), password.text);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => this.failure = failure);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _signInForm(BuildContext context) => AutofillGroup(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.passwordLogin, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: Space.lg),
        TextField(
          controller: phone,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.telephoneNumber],
          decoration: InputDecoration(
            labelText: s.phone,
            prefixIcon: const Icon(
              Icons.phone_iphone_outlined,
              size: 19,
              color: inkMuted,
            ),
          ),
        ),
        const SizedBox(height: Space.md),
        TextField(
          controller: password,
          obscureText: obscurePassword,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          decoration: InputDecoration(
            labelText: s.password,
            prefixIcon: const Icon(
              Icons.lock_outline_rounded,
              size: 19,
              color: inkMuted,
            ),
            suffixIcon: IconButton(
              onPressed: () =>
                  setState(() => obscurePassword = !obscurePassword),
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 19,
                color: inkMuted,
              ),
            ),
          ),
          onSubmitted: (_) => submit(),
        ),
        if (invalidInput || failure != null)
          Container(
            margin: const EdgeInsets.only(top: Space.sm),
            padding: const EdgeInsets.symmetric(
              horizontal: Space.sm,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: dangerSoft,
              borderRadius: BorderRadius.circular(Radii.sm),
              border: Border.all(color: dangerBorder, width: 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.error_outline_rounded,
                    size: 16,
                    color: dangerColor,
                  ),
                ),
                const SizedBox(width: Space.xs),
                Expanded(
                  child: Text(
                    invalidInput
                        ? s.emptyCredentials
                        : failure!.status == 401
                        ? s.invalidCredentials
                        : failureText(s, failure),
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: dangerColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: Space.lg),
        ActionButton(
          loading: busy,
          onPressed: busy ? null : submit,
          child: Text(busy ? s.signingIn : s.signIn),
        ),
        if (widget.privacyNotice.isNotEmpty) ...[
          const SizedBox(height: Space.sm),
          CopyNote(widget.privacyNotice),
        ],
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      actions: [
        LanguagePill(onChanged: widget.onLanguageChanged),
        const SizedBox(width: Space.md),
      ],
    ),
    body: SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = isWideScreen(constraints.maxWidth);
          final theme = Theme.of(context).textTheme;
          final form = _signInForm(context);
          final intro = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const WaxSealMark(size: 58),
              const SizedBox(height: Space.xl),
              Semantics(
                header: true,
                child: Text(
                  widget.title,
                  style: theme.titleLarge?.copyWith(
                    fontSize: 22,
                    color: wide ? surface : ink,
                  ),
                ),
              ),
              if (widget.slogan.isNotEmpty) ...[
                const SizedBox(height: Space.xs),
                Text(
                  widget.slogan,
                  style: theme.bodyLarge?.copyWith(
                    color: wide ? hairline : inkSecondary,
                  ),
                ),
              ],
            ],
          );
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.xl,
                vertical: Space.xxl,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: wide ? 860 : 420),
                child: wide
                    ? Board(
                        borderRadius: Radii.xl,
                        padding: EdgeInsets.zero,
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ColoredBox(
                                  color: ink,
                                  child: Container(
                                    alignment: Alignment.centerLeft,
                                    constraints: const BoxConstraints(
                                      minHeight: 388,
                                    ),
                                    padding: const EdgeInsets.all(40),
                                    child: intro,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.center,
                                  child: Padding(
                                    padding: const EdgeInsets.all(34),
                                    child: form,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          intro,
                          const SizedBox(height: Space.xxl),
                          const Divider(),
                          const SizedBox(height: Space.xl),
                          form,
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class RemoteList extends StatefulWidget {
  const RemoteList({
    super.key,
    required this.load,
    required this.path,
    required this.empty,
    required this.item,
    this.paged = false,
    this.reserveComposeSpace = false,
    this.header,
    this.emptyIcon = Icons.inbox_outlined,
  });
  final Future<List<Json>> Function(String) load;
  final String path;
  final String empty;
  final Widget Function(Json) item;
  final bool paged;
  final bool reserveComposeSpace;
  final Widget? header;
  final IconData emptyIcon;

  @override
  State<RemoteList> createState() => _RemoteListState();
}

class _RemoteListState extends State<RemoteList> {
  AppLocalizations get s => context.l10n;
  int page = 1;
  late Future<List<Json>> data;

  @override
  void initState() {
    super.initState();
    data = load();
  }

  @override
  void didUpdateWidget(covariant RemoteList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      page = 1;
      data = load();
    }
  }

  Future<List<Json>> load() {
    if (!widget.paged) return widget.load(widget.path);
    final path = Uri.parse(widget.path);
    return widget.load(
      path
          .replace(queryParameters: {...path.queryParameters, 'page': '$page'})
          .toString(),
    );
  }

  void change(int value) => setState(() {
    page = value;
    data = load();
  });

  Future<void> _pullRefresh() async {
    final next = load();
    setState(() {
      data = next;
    });
    try {
      await next;
    } catch (_) {
      // Handled by FutureBuilder error state.
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Json>>(
    future: data,
    builder: (context, snap) {
      final rows = snap.data ?? [];
      return contentList(
        [
          if (widget.header != null) widget.header!,
          if (snap.connectionState == ConnectionState.waiting)
            const LinearProgressIndicator(
              color: clay,
              backgroundColor: hairline,
            )
          else if (snap.hasError)
            ErrorState(
              message: failureText(s, snap.error),
              retryLabel: s.retry,
              onRetry: () => change(page),
            )
          else if (rows.isEmpty)
            EmptyState(message: widget.empty, icon: widget.emptyIcon)
          else
            ...rows.map(widget.item),
          if (widget.paged && (page > 1 || rows.length == 20))
            Padding(
              padding: const EdgeInsets.only(top: Space.xs),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed: page > 1 ? () => change(page - 1) : null,
                    child: Text(s.previous),
                  ),
                  Text(
                    s.pageNumber(page),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  OutlinedButton(
                    onPressed: rows.length == 20
                        ? () => change(page + 1)
                        : null,
                    child: Text(s.next),
                  ),
                ],
              ),
            ),
        ],
        onRefresh: _pullRefresh,
        bottomClearance:
            widget.reserveComposeSpace &&
                !isWideScreen(MediaQuery.sizeOf(context).width)
            ? 64
            : 0,
      );
    },
  );
}

Future<String?> askText(
  BuildContext context,
  String title,
  int limit, {
  String initialText = '',
  String description = '',
}) async {
  final s = context.l10n;
  String value = initialText.trim();
  return showDialog<String>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, update) => AlertDialog(
        title: Text(title),
        scrollable: true,
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (description.isNotEmpty) CopyNote(description),
                TextFormField(
                  initialValue: initialText,
                  autofocus: true,
                  minLines: 4,
                  maxLines: 10,
                  maxLength: limit,
                  onChanged: (text) => update(() => value = text.trim()),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          ActionButton(
            compact: true,
            onPressed: value.isEmpty
                ? null
                : () => Navigator.of(context).pop(value),
            child: Text(s.confirm),
          ),
        ],
      ),
    ),
  );
}

class ComposePage extends StatefulWidget {
  const ComposePage({super.key, required this.api, required this.copyText});
  final HeartNoteApi api;
  final UiCopyText copyText;
  @override
  State<ComposePage> createState() => _ComposePageState();
}

class _ComposePageState extends State<ComposePage> {
  AppLocalizations get s => context.l10n;
  final title = TextEditingController();
  final content = TextEditingController();
  String category = 'EMOTION';
  String mood = 'CALM';
  bool sealed = false;
  bool sending = false;

  @override
  void dispose() {
    title.dispose();
    content.dispose();
    super.dispose();
  }

  Future<void> publish() async {
    if (sending) return;
    setState(() => sending = true);
    await runAction(context, () async {
      if (title.text.trim().isEmpty || content.text.trim().isEmpty) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.missingTopic)));
        return;
      }
      await widget.api.request(
        '/topics',
        method: 'POST',
        body: {
          'title': title.text.trim(),
          'content': content.text.trim(),
          'category': category,
          'mood': mood,
          'visibility': sealed ? 'SELF_SEALED' : 'MENTOR_OPEN',
        },
      );
      if (mounted) Navigator.of(context).pop(true);
    });
    if (mounted) setState(() => sending = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.copyText('publish_page_title', s.compose)),
    ),
    bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
        ? null
        : DecoratedBox(
            decoration: const BoxDecoration(
              color: surface,
              border: Border(top: BorderSide(color: hairline)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.lg,
                  vertical: Space.sm,
                ),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 432),
                    child: SizedBox(
                      width: double.infinity,
                      child: ActionButton(
                        loading: sending,
                        onPressed: sending ? null : publish,
                        icon: Icons.send_rounded,
                        child: Text(sending ? s.submitting : s.publish),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
    body: contentList([
      Board(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: title,
              maxLength: 120,
              textInputAction: TextInputAction.next,
              style: Theme.of(context).textTheme.titleLarge,
              decoration: InputDecoration(labelText: s.title, filled: false),
            ),
            const SizedBox(height: Space.sm),
            TextField(
              controller: content,
              minLines: 8,
              maxLines: 12,
              maxLength: 10000,
              textAlignVertical: TextAlignVertical.top,
              decoration: InputDecoration(
                labelText: widget.copyText(
                  'publish_content_placeholder',
                  s.notePrompt,
                ),
                alignLabelWithHint: true,
                filled: false,
              ),
            ),
          ],
        ),
      ),
      Board(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.category, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: Space.xs),
            Wrap(
              spacing: Space.xs,
              runSpacing: Space.xs,
              children: [
                for (final entry in categoryLabels(s).entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: category == entry.key,
                    showCheckmark: false,
                    onSelected: sending
                        ? null
                        : (_) => setState(() => category = entry.key),
                  ),
              ],
            ),
            const SizedBox(height: Space.md),
            const Divider(height: 1),
            const SizedBox(height: Space.md),
            Text(s.mood, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: Space.xs),
            Wrap(
              spacing: Space.xs,
              runSpacing: Space.xs,
              children: [
                for (final entry in moodLabels(
                  s,
                ).entries.where((e) => e.key != 'HAPPY'))
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: mood == entry.key,
                    showCheckmark: false,
                    onSelected: sending
                        ? null
                        : (_) => setState(() => mood = entry.key),
                  ),
              ],
            ),
          ],
        ),
      ),
      Board(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.xs,
        ),
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: sealed ? claySoft : paper,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            alignment: Alignment.center,
            child: Icon(
              sealed
                  ? Icons.lock_outline_rounded
                  : Icons.volunteer_activism_outlined,
              size: 20,
              color: sealed ? clay : inkSecondary,
            ),
          ),
          value: sealed,
          title: Text(
            sealed
                ? widget.copyText('publish_sealed_title', s.sealedOnly)
                : widget.copyText('publish_open_title', s.openToMentors),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              sealed
                  ? widget.copyText('publish_sealed_desc', s.sealedTopicHint)
                  : widget.copyText('publish_open_desc', s.openTopicHint),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          onChanged: sending ? null : (value) => setState(() => sealed = value),
        ),
      ),
    ]),
  );
}

class TopicPage extends StatefulWidget {
  const TopicPage({
    super.key,
    required this.api,
    required this.copyText,
    required this.id,
    required this.mentor,
    required this.canAccept,
    required this.minimum,
  });
  final HeartNoteApi api;
  final UiCopyText copyText;
  final String id;
  final bool mentor;
  final bool canAccept;
  final int minimum;
  @override
  State<TopicPage> createState() => _TopicPageState();
}

class _TopicPageState extends State<TopicPage> {
  AppLocalizations get s => context.l10n;
  String get path => '${widget.mentor ? '/mentor' : ''}/topics/${widget.id}';
  late Future<Json> data;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    data = widget.api.object(path);
  }

  void reload() => setState(() {
    data = widget.api.object(path);
  });

  Future<void> _pullRefresh() async {
    final next = widget.api.object(path);
    setState(() {
      data = next;
    });
    try {
      await next;
    } catch (_) {
      // Handled by FutureBuilder error state.
    }
  }

  Future<void> change(
    String suffix, {
    Json? body,
    String method = 'POST',
    bool leave = false,
  }) async {
    if (busy || !mounted) return;
    setState(() => busy = true);
    await runAction(context, () async {
      await widget.api.request(suffix, method: method, body: body);
      if (!mounted) return;
      if (leave) {
        Navigator.of(context).pop();
      } else {
        reload();
      }
    });
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.mentor
            ? s.mentorTopic
            : widget.copyText('topic_detail_title', s.topicDetail),
      ),
    ),
    body: FutureBuilder<Json>(
      future: data,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: clay));
        }
        if (snap.hasError) {
          return contentList([
            ErrorState(
              message: failureText(s, snap.error),
              retryLabel: s.retry,
              onRetry: reload,
            ),
          ]);
        }
        final record = snap.data!;
        final topic = record['topic'] as Json;
        final status = topic['topic_status'];
        final cat = categoryLabels(s)[topic['category_code']];
        final moodLabel = moodLabels(s)[topic['mood_code']];
        final followups = jsonRows(record['followups']);
        final replies = widget.mentor
            ? const <Json>[]
            : jsonRows(record['replies']);
        final waiting = widget.copyText('topic_waiting_desc', '');

        return contentList([
          Board(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    '${topic['title']}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: Space.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          statusTag(s, status),
                          if (cat != null) FlatTag(cat),
                          if (moodLabel != null)
                            FlatTag(
                              moodLabel,
                              background: claySoft,
                              foreground: clay,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Space.xs),
                    Text(
                      relativeTime(s, topic['created_at']),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: Space.sm),
                const Divider(height: 1),
                const SizedBox(height: Space.sm),
                Text(
                  '${topic['content']}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
          if (followups.isNotEmpty) ...[
            SectionLabel(s.followUp),
            for (final note in followups)
              Container(
                decoration: BoxDecoration(
                  color: paper,
                  borderRadius: BorderRadius.circular(Radii.lg),
                  border: Border.all(color: hairline, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: Container(
                  decoration: const BoxDecoration(
                    border: Border(left: BorderSide(color: clay, width: 3.5)),
                  ),
                  padding: const EdgeInsets.all(Space.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          FlatTag(
                            s.followUp,
                            background: claySoft,
                            foreground: clay,
                          ),
                          const Spacer(),
                          Text(
                            relativeTime(s, note['created_at']),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: Space.xs),
                      Text(
                        '${note['content']}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
          ],
          if (!widget.mentor &&
              replies.isEmpty &&
              waiting.isNotEmpty &&
              (status == 'WAIT_FIRST' || status == 'OPEN') &&
              topic['visibility_mode'] != 'SELF_SEALED')
            CopyNote(waiting),
          if (replies.isNotEmpty) ...[
            SectionLabel(widget.copyText('topic_reply_header', s.replies)),
            for (final reply in replies)
              Builder(
                builder: (context) {
                  final mentorName =
                      reply['display_name']?.toString() ?? s.mentors;
                  final initial = mentorName.isNotEmpty
                      ? mentorName.substring(0, 1)
                      : s.mentorFallbackInitial;
                  return Board(
                    padding: const EdgeInsets.all(Space.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AvatarBadge(initial, size: 36),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.replyFrom(mentorName),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  Text(
                                    relativeTime(s, reply['delivered_at']),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Space.sm),
                        Text(
                          '${reply['content']}',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: Space.md),
                        const Divider(height: 1),
                        const SizedBox(height: Space.sm),
                        if (reply['user_rating_score'] != null)
                          FlatTag(
                            s.rated(reply['user_rating_score'] ?? '—'),
                            background: claySoft,
                            foreground: clay,
                            icon: Icons.star_rounded,
                          )
                        else
                          Wrap(
                            spacing: Space.xs,
                            runSpacing: Space.xs,
                            children: [
                              for (var score = 1; score <= 5; score++)
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 40),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed: busy
                                      ? null
                                      : () => change(
                                          '/replies/${reply['id']}/rating',
                                          method: 'PUT',
                                          body: {'score': score},
                                        ),
                                  icon: const Icon(
                                    Icons.star_outline_rounded,
                                    size: 16,
                                    color: clay,
                                  ),
                                  label: Text(s.stars(score)),
                                ),
                            ],
                          ),
                      ],
                    ),
                  );
                },
              ),
          ],
          if (widget.mentor &&
              widget.canAccept &&
              (status == 'WAIT_FIRST' || status == 'HAS_FOLLOWUP'))
            ActionButton(
              loading: busy,
              icon: Icons.edit_outlined,
              onPressed: busy
                  ? null
                  : () async {
                      final value = await askText(
                        context,
                        widget.copyText('mentor_editor_title', s.writeReply),
                        10000,
                        description: [
                          widget.copyText('mentor_editor_desc', ''),
                          s.replyMinimum(widget.minimum),
                        ].where((line) => line.isNotEmpty).join('\n'),
                      );
                      if (value != null) {
                        await change(
                          '$path/replies',
                          body: {'content': value},
                          leave: true,
                        );
                      }
                    },
              child: Text(s.writeReply),
            ),
          if (!widget.mentor &&
              (status == 'REPLIED' || status == 'HAS_FOLLOWUP'))
            ActionButton(
              loading: busy,
              icon: Icons.add_comment_outlined,
              onPressed: busy
                  ? null
                  : () async {
                      final value = await askText(context, s.followUp, 1500);
                      if (value != null) {
                        await change(
                          '$path/followups',
                          body: {'content': value},
                        );
                      }
                    },
              child: Text(s.followUp),
            ),
          if (!widget.mentor && status != 'CLOSED')
            OutlinedButton.icon(
              icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
              onPressed: busy
                  ? null
                  : () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(s.confirmClose),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(s.cancel),
                            ),
                            ActionButton(
                              compact: true,
                              onPressed: () => Navigator.pop(context, true),
                              child: Text(s.finish),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) await change('$path/close');
                    },
              label: Text(s.closeTopic),
            ),
        ], onRefresh: _pullRefresh);
      },
    ),
  );
}

class _NotificationsPage extends StatefulWidget {
  const _NotificationsPage({required this.api});
  final HeartNoteApi api;

  @override
  State<_NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<_NotificationsPage> {
  AppLocalizations get s => context.l10n;
  String readStatus = 'ALL';
  int revision = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(s.notifications)),
    body: KeyedSubtree(
      key: ValueKey((readStatus, revision)),
      child: RemoteList(
        load: widget.api.list,
        path: Uri(
          path: '/notifications',
          queryParameters: {if (readStatus != 'ALL') 'readStatus': readStatus},
        ).toString(),
        empty: s.noNotifications,
        emptyIcon: Icons.notifications_none_outlined,
        header: Padding(
          padding: const EdgeInsets.only(bottom: Space.sm),
          child: ListFilterToolbar(
            statusOptions: [
              ('ALL', s.allStatus),
              ('UNREAD', s.unread),
              ('READ', s.read),
            ],
            selectedStatus: readStatus,
            onSelectStatus: (value) => setState(() => readStatus = value),
            onRefresh: () => setState(() => revision++),
            refreshLabel: s.poolRefresh,
          ),
        ),
        item: (row) {
          final read = enabled(row['is_read']);
          final notice = notificationText(s, row);
          return Board(
            accentColor: read ? null : clay,
            onTap: () async {
              await runAction(
                context,
                () => widget.api.request(
                  '/notifications/${row['id']}/read',
                  method: 'PUT',
                ),
              );
              if (mounted) setState(() => revision++);
            },
            padding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: 14,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: read ? paper : claySoft,
                    borderRadius: BorderRadius.circular(Radii.md),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    read
                        ? Icons.mark_email_read_outlined
                        : Icons.mail_outline_rounded,
                    size: 19,
                    color: read ? inkMuted : clay,
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (!read) ...[
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: clay,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Expanded(
                            child: Text(
                              notice.$1,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: read ? inkSecondary : ink),
                            ),
                          ),
                          const SizedBox(width: Space.xs),
                          Text(
                            relativeTime(s, row['created_at']),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      if (notice.$2.isNotEmpty) ...[
                        const SizedBox(height: Space.xxs),
                        Text(
                          notice.$2,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
