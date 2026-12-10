import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:heartnote_app/api.dart';
import 'package:heartnote_app/l10n/app_localizations.dart';
import 'package:heartnote_app/main.dart';
import 'package:heartnote_app/strings.dart';
import 'package:heartnote_app/ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

http.Response _ok(Object? data) => http.Response.bytes(
  utf8.encode(jsonEncode({'code': 0, 'message': 'ok', 'data': data})),
  200,
);

void main() {
  test('formats China Standard Time database values in both languages', () {
    const date = '2000-01-01T00:00:00';
    final chinese = lookupAppLocalizations(const Locale('zh'));
    final english = lookupAppLocalizations(const Locale('en'));
    expect(relativeTime(chinese, date), endsWith('天前'));
    expect(relativeTime(english, date), endsWith('days ago'));
    expect(relativeTime(chinese, 'invalid'), isEmpty);
  });

  testWidgets('login validates empty inputs and toggles password visibility', (
    tester,
  ) async {
    final api = HeartNoteApi(
      base: 'http://127.0.0.1:7083/api/v1/app',
      client: MockClient((request) async {
        if (request.url.path.endsWith('/bootstrap')) {
          return _ok({'features': {}, 'copy': {}});
        }
        return _ok({});
      }),
    );
    addTearDown(api.close);

    tester.platformDispatcher.localeTestValue = const Locale('zh');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(HeartNote(api: api));
    await tester.pumpAndSettle();

    await tester.tap(find.text('进入悄悄说'));
    await tester.pumpAndSettle();
    expect(find.text('请输入手机号和密码'), findsOneWidget);

    final passwordFieldBefore = tester.widget<TextField>(
      find.byType(TextField).at(1),
    );
    expect(passwordFieldBefore.obscureText, isTrue);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();

    final passwordFieldAfter = tester.widget<TextField>(
      find.byType(TextField).at(1),
    );
    expect(passwordFieldAfter.obscureText, isFalse);
  });

  testWidgets(
    'mentor login enters mentor workspace directly without switch-to-user button on PC and mobile',
    (tester) async {
      final api = HeartNoteApi(
        base: 'http://127.0.0.1:7083/api/v1/app',
        client: MockClient((request) async {
          final path = request.url.path;
          if (path.endsWith('/bootstrap')) {
            return _ok({'features': {}, 'copy': {}});
          }
          if (path.endsWith('/auth/login')) {
            return _ok({
              'accessToken': 'mentor-token',
              'profile': {
                'nickname': '李沐阳',
                'anonymousCode': '悄悄友#2001',
                'identity': 'MENTOR',
                'userType': 'MENTOR',
                'canViewMentors': false,
                'canSwitchIdentity': true,
                'canAccept': true,
                'workStatus': 'ACCEPTING',
              },
            });
          }
          if (path.endsWith('/mentor/topics')) {
            return _ok([
              {
                'id': 't-1',
                'title': '最近工作压力很大',
                'category_code': 'WORK',
                'topic_status': 'WAIT_FIRST',
                'anonymous_code_snapshot': '悄悄友#8492',
                'created_at': '2026-12-07T01:00:00',
              },
            ]);
          }
          if (path.endsWith('/mentor/replies')) {
            return _ok([
              {
                'id': 'r-1',
                'topic_title_snapshot': '关于自我成长的困惑',
                'content': '请给自己多一点耐心，一步一步来。',
                'review_status': 'REJECTED',
                'review_remark': '建议补充更具共情的引导。',
                'created_at': '2026-12-07T01:00:00',
              },
            ]);
          }
          return _ok({});
        }),
      );
      addTearDown(api.close);

      // Test on PC desktop viewport (1280x800) with zh locale
      tester.platformDispatcher.localeTestValue = const Locale('zh');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(HeartNote(api: api));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), '13900132001');
      await tester.enterText(find.byType(TextField).at(1), '123456');
      await tester.tap(find.text('进入悄悄说'));
      await tester.pumpAndSettle();

      // Directly enters Mentor UI with NavigationRail on PC
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.textContaining('悄悄说 · 导师端'),
        ),
        findsOneWidget,
      );
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('最近工作压力很大'), findsOneWidget);
      expect(find.text('悄悄友#8492'), findsOneWidget);

      // Check Replies tab and rejected feedback box
      await tester.tap(find.text('回信记录'));
      await tester.pumpAndSettle();
      expect(find.text('关于自我成长的困惑'), findsOneWidget);
      await tester.tap(find.text('关于自我成长的困惑'));
      await tester.pumpAndSettle();
      expect(find.text('建议补充更具共情的引导。'), findsOneWidget);
      expect(find.text('修改并重新提交'), findsOneWidget);

      // Navigate to Mentor Center and verify NO "切换到用户端" button exists
      await tester.tap(find.text('导师中心'));
      await tester.pumpAndSettle();
      expect(find.text('切换到用户端'), findsNothing);
      expect(find.text('退出登录'), findsOneWidget);

      // Resize to mobile (390x844 iOS/Android) and verify bottom NavigationBar
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
    },
  );

  testWidgets(
    'mentor topic pool and reply records render compact TSearchBar, single-row refresh button, and advanced filters',
    (tester) async {
      final requestedUris = <Uri>[];
      final api = HeartNoteApi(
        base: 'http://127.0.0.1:7083/api/v1/app',
        client: MockClient((request) async {
          requestedUris.add(request.url);
          final path = request.url.path;
          if (path.endsWith('/bootstrap')) {
            return _ok({'features': {}, 'copy': {}});
          }
          if (path.endsWith('/auth/login')) {
            return _ok({
              'accessToken': 'mentor-token',
              'profile': {
                'nickname': '李沐阳',
                'anonymousCode': '悄悄友#2001',
                'identity': 'MENTOR',
                'userType': 'MENTOR',
                'canViewMentors': false,
                'canSwitchIdentity': true,
                'canAccept': true,
                'workStatus': 'ACCEPTING',
              },
            });
          }
          if (path.endsWith('/mentor/topics') ||
              path.endsWith('/mentor/replies')) {
            return _ok([]);
          }
          return _ok({});
        }),
      );
      addTearDown(api.close);

      tester.platformDispatcher.localeTestValue = const Locale('zh');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(HeartNote(api: api));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), '13900132001');
      await tester.enterText(find.byType(TextField).at(1), '123456');
      await tester.tap(find.text('进入悄悄说'));
      await tester.pumpAndSettle();

      // Verify compact 36px TSearchBar + unified 36px Filter & Refresh buttons aligned on the exact same row on 390px mobile
      expect(find.byType(TSearchBar), findsOneWidget);
      final searchRect = tester.getRect(find.byType(CompactSearchBar));
      final filterRect = tester.getRect(find.byType(FilterTriggerButton));
      final refreshRect = tester.getRect(find.byType(InlineRefreshButton));
      expect(searchRect.height, kToolbarControlHeight);
      expect(filterRect.height, kToolbarControlHeight);
      expect(refreshRect.height, kToolbarControlHeight);
      expect((searchRect.center.dy - filterRect.center.dy).abs(), lessThan(1));
      expect((searchRect.center.dy - refreshRect.center.dy).abs(), lessThan(1));

      // Open Topic Pool filter bottom sheet & verify vue-pc-aligned left-label + stadium pill layout
      await tester.tap(find.text('筛选'));
      await tester.pumpAndSettle();
      expect(find.text('筛选条件'), findsOneWidget);
      expect(find.text('分类'), findsOneWidget);
      expect(find.text('状态'), findsOneWidget);
      expect(find.text('时间'), findsOneWidget);
      expect(find.text('排序'), findsOneWidget);

      final labelRect = tester.getRect(find.text('分类'));
      final chipRect = tester.getRect(find.text('工作学习'));
      expect(labelRect.right, lessThan(chipRect.left));
      expect(chipRect.width, lessThan(140));

      await tester.tap(find.text('工作学习'));
      await tester.tap(find.text('近7天'));
      await tester.tap(find.text('最早发布'));
      await tester.tap(find.text('确认筛选'));
      await tester.pumpAndSettle();

      final lastTopicUri = requestedUris.lastWhere(
        (u) => u.path.endsWith('/mentor/topics'),
      );
      expect(lastTopicUri.queryParameters['category'], 'WORK');
      expect(lastTopicUri.queryParameters['timeRange'], '7D');
      expect(lastTopicUri.queryParameters['sortBy'], 'EARLIEST');
      expect(find.text('工作学习'), findsOneWidget);
      expect(find.text('近7天'), findsOneWidget);
      expect(find.text('最早发布'), findsOneWidget);

      // Remove a single active filter chip directly from the strip
      await tester.tap(find.text('近7天'));
      await tester.pumpAndSettle();
      final afterRemoveUri = requestedUris.lastWhere(
        (u) => u.path.endsWith('/mentor/topics'),
      );
      expect(afterRemoveUri.queryParameters['category'], 'WORK');
      expect(afterRemoveUri.queryParameters['timeRange'], isNull);

      // Switch to Reply Records tab and apply timeRange + ratingFilter via bottom sheet
      await tester.tap(find.text('回信记录'));
      await tester.pumpAndSettle();
      expect(find.byType(TSearchBar), findsOneWidget);

      await tester.tap(find.text('筛选'));
      await tester.pumpAndSettle();
      expect(find.text('筛选条件'), findsOneWidget);
      expect(find.text('状态'), findsOneWidget);
      expect(find.text('时间'), findsOneWidget);
      expect(find.text('评分'), findsOneWidget);

      await tester.tap(find.text('近30天'));
      await tester.tap(find.text('4~5星好评'));
      await tester.tap(find.text('确认筛选'));
      await tester.pumpAndSettle();

      final lastReplyUri = requestedUris.lastWhere(
        (u) => u.path.endsWith('/mentor/replies'),
      );
      expect(lastReplyUri.queryParameters['timeRange'], '30D');
      expect(lastReplyUri.queryParameters['ratingFilter'], 'HIGH');
      expect(find.text('近30天'), findsOneWidget);
      expect(find.text('4~5星好评'), findsOneWidget);
    },
  );

  testWidgets(
    'user workspace renders topics, topic detail rating, relax page, and time capsule',
    (tester) async {
      var ratedScore = 0;
      var breathingReads = 0;
      int? loggedBreathingSeconds;
      String? shreddedWorry;
      String? excludedQuote;
      var resonated = false;
      final api = HeartNoteApi(
        base: 'http://127.0.0.1:7083/api/v1/app',
        client: MockClient((request) async {
          final path = request.url.path;
          if (path.endsWith('/bootstrap')) {
            return _ok({
              'features': {
                'mood_checkin_enabled': 'true',
                'relax_module_enabled': 'true',
                'relax_breath_enabled': 'true',
                'relax_shredder_enabled': 'true',
                'time_capsule_enabled': 'true',
              },
              'copy': {},
            });
          }
          if (path.endsWith('/auth/login')) {
            return _ok({
              'accessToken': 'user-token',
              'profile': {
                'nickname': '林小满',
                'anonymousCode': '悄悄友#8492',
                'identity': 'USER',
                'userType': 'USER',
                'canViewMentors': false,
                'canSwitchIdentity': false,
                'canAccept': false,
                'workStatus': 'RESTING',
              },
            });
          }
          if (path.endsWith('/topics')) {
            return _ok([
              {
                'id': 'topic-1',
                'title': '深夜有点睡不着',
                'category_code': 'EMOTION',
                'topic_status': 'REPLIED',
                'visibility_mode': 'MENTOR_OPEN',
                'created_at': '2026-12-07T01:00:00',
              },
            ]);
          }
          if (path.endsWith('/topics/topic-1')) {
            return _ok({
              'topic': {
                'id': 'topic-1',
                'title': '深夜有点睡不着',
                'content': '想找人说说话，理清最近的情绪。',
                'category_code': 'EMOTION',
                'mood_code': 'ANXIOUS',
                'topic_status': 'REPLIED',
                'created_at': '2026-12-07T01:00:00',
              },
              'followups': [],
              'replies': [
                {
                  'id': 'reply-1',
                  'display_name': '李沐阳',
                  'content': '夜深时思绪容易放大，先做一个慢呼吸吧。',
                  'delivered_at': '2026-12-07T01:30:00',
                  'user_rating_score': ratedScore == 0 ? null : ratedScore,
                },
              ],
            });
          }
          if (path.endsWith('/replies/reply-1/rating')) {
            ratedScore = 5;
            return _ok({});
          }
          if (path.endsWith('/moods') || path.endsWith('/capsules')) {
            return _ok([]);
          }
          if (path.endsWith('/relax/breath')) {
            if (request.method == 'POST') {
              loggedBreathingSeconds =
                  jsonDecode(request.body)['seconds'] as int;
            } else {
              breathingReads++;
            }
            return _ok({'seconds': 120});
          }
          if (path.endsWith('/relax/shreds')) {
            shreddedWorry =
                jsonDecode(utf8.decode(request.bodyBytes))['content'] as String;
            return _ok({
              'id': 'q-1',
              'quote_content': '慢慢来，一切都会有回响。',
              'author_tag': '暖心签',
            });
          }
          if (path.endsWith('/relax/quotes')) {
            excludedQuote = request.url.queryParameters['exclude'];
            return _ok({
              'id': 'q-2',
              'quote_content': '给自己一点喘息的时间。',
              'author_tag': '暖心签',
            });
          }
          if (path.endsWith('/relax/quotes/q-2/resonance')) {
            resonated = request.method == 'PUT';
            return _ok({});
          }
          return _ok({});
        }),
      );
      addTearDown(api.close);

      tester.platformDispatcher.localeTestValue = const Locale('zh');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(HeartNote(api: api));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), '13800136290');
      await tester.enterText(find.byType(TextField).at(1), '123456');
      await tester.tap(find.text('进入悄悄说'));
      await tester.pumpAndSettle();

      expect(find.text('写悄悄话'), findsOneWidget);
      expect(find.text('今日心情晴雨表'), findsOneWidget);
      expect(find.text('深夜有点睡不着'), findsOneWidget);
      expect(find.text('心事'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.textContaining('心事'),
        ),
        findsOneWidget,
      );

      final writeButton = find.text('写悄悄话');
      final navigationBar = find.byType(NavigationBar);
      expect(
        tester.getRect(writeButton).bottom,
        lessThan(tester.getRect(navigationBar).top),
      );
      expect(tester.getCenter(writeButton).dx, greaterThan(195));
      await tester.tap(writeButton);
      await tester.pumpAndSettle();
      expect(find.text('写下悄悄话'), findsOneWidget);
      expect(find.text('发表悄悄话'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Open topic detail and rate 5 stars
      await tester.tap(find.text('深夜有点睡不着'));
      await tester.pumpAndSettle();
      expect(find.text('李沐阳的回信'), findsOneWidget);
      await tester.tap(find.text('5 星'));
      await tester.pumpAndSettle();
      expect(find.text('已评价 5 星'), findsOneWidget);

      // Back to home and navigate to Relax tab
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('轻解压'));
      await tester.pumpAndSettle();
      expect(find.text('轻解压'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.textContaining('轻解压'),
        ),
        findsOneWidget,
      );
      expect(find.text('静心呼吸'), findsOneWidget);
      expect(find.text('烦恼碎纸机'), findsOneWidget);
      expect(find.byType(SegmentedButton<bool>), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(breathingReads, 0);

      await tester.tap(find.text('静心呼吸'));
      await tester.pumpAndSettle();
      expect(find.text('烦恼碎纸机'), findsNothing);
      expect(find.text('4·7·8'), findsOneWidget);
      expect(breathingReads, 1);
      await tester.tap(find.text('4-4-4'));
      await tester.pumpAndSettle();
      expect(find.text('4·4·4'), findsOneWidget);
      await tester.tap(find.text('开始呼吸引导'));
      await tester.pumpAndSettle();
      expect(find.text('轻轻吸气'), findsOneWidget);
      expect(find.byType(SegmentedButton<bool>), findsNothing);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('结束这次呼吸练习？'), findsOneWidget);
      await tester.tap(find.text('继续练习'));
      await tester.pumpAndSettle();
      expect(find.text('轻轻吸气'), findsOneWidget);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      await tester.tap(find.text('结束并记录'));
      await tester.pumpAndSettle();
      expect(loggedBreathingSeconds, greaterThanOrEqualTo(1));
      expect(find.text('累计静心 120 秒'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text('烦恼碎纸机'));
      await tester.pumpAndSettle();
      expect(find.text('开始呼吸引导'), findsNothing);
      final submitWorry = find.text('投入碎纸机清零');
      expect(
        tester
            .widget<ActionButton>(
              find.ancestor(
                of: submitWorry,
                matching: find.byType(ActionButton),
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.enterText(find.byType(TextField), '  今天有点累  ');
      await tester.pump();
      await tester.tap(submitWorry);
      await tester.pumpAndSettle();
      expect(shreddedWorry, '今天有点累');
      expect(find.byType(TextField), findsNothing);
      expect(find.text('慢慢来，一切都会有回响。'), findsOneWidget);
      await tester.tap(find.text('换一签'));
      await tester.pumpAndSettle();
      expect(excludedQuote, 'q-1');
      expect(find.text('给自己一点喘息的时间。'), findsOneWidget);
      await tester.tap(find.text('有共鸣'));
      await tester.pumpAndSettle();
      expect(resonated, isTrue);
      expect(find.text('已共鸣'), findsOneWidget);
      await tester.tap(find.text('再写一条'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Navigate to My Account and open Time Capsule
      await tester.tap(find.text('我的'));
      await tester.pumpAndSettle();
      expect(find.text('我的'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.textContaining('我的'),
        ),
        findsOneWidget,
      );
      expect(find.text('时光慢递'), findsOneWidget);
      await tester.tap(find.text('时光慢递'));
      await tester.pumpAndSettle();
      expect(find.text('写给未来的自己'), findsOneWidget);
      expect(find.text('30 天'), findsOneWidget);
      expect(find.text('封存中'), findsOneWidget);
      expect(find.text('已开启'), findsOneWidget);
    },
  );

  testWidgets(
    'user topics, mentors, capsules, and notifications wire server-side filters',
    (tester) async {
      final requestedUris = <Uri>[];
      final api = HeartNoteApi(
        base: 'http://127.0.0.1:7083/api/v1/app',
        client: MockClient((request) async {
          requestedUris.add(request.url);
          final path = request.url.path;
          if (path.endsWith('/bootstrap')) {
            return _ok({
              'features': {'time_capsule_enabled': 'true'},
              'copy': {},
            });
          }
          if (path.endsWith('/auth/login')) {
            return _ok({
              'accessToken': 'user-token',
              'profile': {
                'nickname': '林小满',
                'anonymousCode': '悄悄友#8492',
                'identity': 'USER',
                'userType': 'USER',
                'canViewMentors': true,
                'canSwitchIdentity': false,
                'canAccept': false,
                'workStatus': 'RESTING',
              },
            });
          }
          if (path.endsWith('/topics') ||
              path.endsWith('/mentors') ||
              path.endsWith('/notifications') ||
              path.endsWith('/capsules')) {
            return _ok([]);
          }
          return _ok({});
        }),
      );
      addTearDown(api.close);

      tester.platformDispatcher.localeTestValue = const Locale('zh');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(HeartNote(api: api));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), '13800136290');
      await tester.enterText(find.byType(TextField).at(1), '123456');
      await tester.tap(find.text('进入悄悄说'));
      await tester.pumpAndSettle();

      // User Topics filter via bottom sheet
      await tester.tap(find.text('筛选'));
      await tester.pumpAndSettle();
      expect(find.text('筛选条件'), findsOneWidget);
      await tester.tap(find.text('情绪压力'));
      await tester.tap(find.text('近7天'));
      await tester.tap(find.text('确认筛选'));
      await tester.pumpAndSettle();
      final topicUri = requestedUris.lastWhere(
        (u) => u.path.endsWith('/topics'),
      );
      expect(topicUri.queryParameters['category'], 'EMOTION');
      expect(topicUri.queryParameters['timeRange'], '7D');

      // Mentors directory filter
      await tester.tap(find.text('导师'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('接单中'));
      await tester.pumpAndSettle();
      final mentorUri = requestedUris.lastWhere(
        (u) => u.path.endsWith('/mentors'),
      );
      expect(mentorUri.queryParameters['accepting'], 'OPEN');

      // Notifications readStatus filter
      await tester.tap(find.byTooltip('消息'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('未读'));
      await tester.pumpAndSettle();
      final notifyUri = requestedUris.lastWhere(
        (u) => u.path.endsWith('/notifications'),
      );
      expect(notifyUri.queryParameters['readStatus'], 'UNREAD');
    },
  );

  testWidgets(
    'language switches only from the top popup menu before and after login',
    (tester) async {
      final api = HeartNoteApi(
        base: 'http://127.0.0.1:7083/api/v1/app',
        client: MockClient((request) async {
          final path = request.url.path;
          if (path.endsWith('/bootstrap')) {
            return _ok({
              'features': {},
              'copy': {'auth_brand_title': '旧版中文文案'},
              'copyByLocale': {
                'zh-CN': {'auth_brand_title': '中文品牌文案'},
                'en-US': {
                  'auth_brand_title': 'Configured English Brand',
                  'user_profile_title': 'Configured Account Title',
                },
              },
            });
          }
          if (path.endsWith('/auth/login')) {
            return _ok({
              'accessToken': 'user-token',
              'profile': {
                'nickname': '林小满',
                'anonymousCode': '悄悄友#8492',
                'identity': 'USER',
                'userType': 'USER',
                'canViewMentors': false,
                'canSwitchIdentity': false,
                'canAccept': false,
                'workStatus': 'RESTING',
              },
            });
          }
          if (path.endsWith('/topics')) return _ok([]);
          return _ok({});
        }),
      );
      addTearDown(api.close);

      tester.platformDispatcher.localeTestValue = const Locale('zh');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(HeartNote(api: api));
      await tester.pumpAndSettle();

      expect(find.text('进入悄悄说'), findsOneWidget);
      expect(find.text('中文品牌文案'), findsOneWidget);
      expect(find.text('旧版中文文案'), findsNothing);
      await tester.tap(find.text('简体中文'));
      await tester.pumpAndSettle();
      expect(find.byType(PopupMenuItem<String>), findsNWidgets(2));
      expect(find.byType(BottomSheet), findsNothing);
      expect(
        tester.getRect(find.text('English')).bottom,
        lessThan(tester.getRect(find.byType(TextField).first).top),
      );
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Sign in with password'), findsOneWidget);
      expect(find.text('Configured English Brand'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), '13800136290');
      await tester.enterText(find.byType(TextField).at(1), '123456');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('My account'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.textContaining('Configured Account Title'),
        ),
        findsOneWidget,
      );
      expect(find.text('App language'), findsNothing);
      expect(find.text('Sign out'), findsOneWidget);

      await tester.tap(find.byTooltip('App language'));
      await tester.pumpAndSettle();
      expect(find.byType(PopupMenuItem<String>), findsNWidgets(2));
      expect(find.byType(BottomSheet), findsNothing);
      expect(
        find.descendant(
          of: find.byType(PopupMenuItem<String>),
          matching: find.byIcon(Icons.check_rounded),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('简体中文'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('界面语言'), findsOneWidget);
      expect(find.text('界面语言'), findsNothing);
      expect(find.text('退出登录'), findsOneWidget);
    },
  );
}
