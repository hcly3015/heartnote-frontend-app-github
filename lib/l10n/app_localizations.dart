// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('zh'),
    Locale('en'),
  ];

  /// No description provided for @brand.
  ///
  /// In zh, this message translates to:
  /// **'悄悄说'**
  String get brand;

  /// No description provided for @mentorBrand.
  ///
  /// In zh, this message translates to:
  /// **'悄悄说 · 导师端'**
  String get mentorBrand;

  /// No description provided for @welcome.
  ///
  /// In zh, this message translates to:
  /// **'有些话不必说给所有人听，留在这里就好'**
  String get welcome;

  /// No description provided for @topics.
  ///
  /// In zh, this message translates to:
  /// **'心事'**
  String get topics;

  /// No description provided for @topicPool.
  ///
  /// In zh, this message translates to:
  /// **'话题池'**
  String get topicPool;

  /// No description provided for @replies.
  ///
  /// In zh, this message translates to:
  /// **'回信记录'**
  String get replies;

  /// No description provided for @mentors.
  ///
  /// In zh, this message translates to:
  /// **'导师'**
  String get mentors;

  /// No description provided for @relax.
  ///
  /// In zh, this message translates to:
  /// **'轻解压'**
  String get relax;

  /// No description provided for @mentorCenter.
  ///
  /// In zh, this message translates to:
  /// **'导师中心'**
  String get mentorCenter;

  /// No description provided for @myAccount.
  ///
  /// In zh, this message translates to:
  /// **'我的'**
  String get myAccount;

  /// No description provided for @notifications.
  ///
  /// In zh, this message translates to:
  /// **'消息'**
  String get notifications;

  /// No description provided for @compose.
  ///
  /// In zh, this message translates to:
  /// **'写下悄悄话'**
  String get compose;

  /// No description provided for @writeNote.
  ///
  /// In zh, this message translates to:
  /// **'写悄悄话'**
  String get writeNote;

  /// No description provided for @noNotifications.
  ///
  /// In zh, this message translates to:
  /// **'暂无消息'**
  String get noNotifications;

  /// No description provided for @emptyPool.
  ///
  /// In zh, this message translates to:
  /// **'暂无待倾听话题'**
  String get emptyPool;

  /// No description provided for @emptyTopics.
  ///
  /// In zh, this message translates to:
  /// **'还没有写下的悄悄话'**
  String get emptyTopics;

  /// No description provided for @listen.
  ///
  /// In zh, this message translates to:
  /// **'待倾听心声'**
  String get listen;

  /// No description provided for @privateListener.
  ///
  /// In zh, this message translates to:
  /// **'倾诉者身份已脱敏，请温和回应'**
  String get privateListener;

  /// No description provided for @userSlogan.
  ///
  /// In zh, this message translates to:
  /// **'把心事轻轻放下，每一次倾诉都会被温柔守候'**
  String get userSlogan;

  /// No description provided for @privateSeal.
  ///
  /// In zh, this message translates to:
  /// **'私密封存'**
  String get privateSeal;

  /// No description provided for @noReplies.
  ///
  /// In zh, this message translates to:
  /// **'暂无回信'**
  String get noReplies;

  /// No description provided for @reviewFeedback.
  ///
  /// In zh, this message translates to:
  /// **'查看回信进度与评审反馈'**
  String get reviewFeedback;

  /// No description provided for @editReply.
  ///
  /// In zh, this message translates to:
  /// **'修改回信'**
  String get editReply;

  /// No description provided for @resubmitReply.
  ///
  /// In zh, this message translates to:
  /// **'修改并重新提交'**
  String get resubmitReply;

  /// No description provided for @noMentors.
  ///
  /// In zh, this message translates to:
  /// **'暂无认证导师'**
  String get noMentors;

  /// No description provided for @listeningMentors.
  ///
  /// In zh, this message translates to:
  /// **'倾听导师'**
  String get listeningMentors;

  /// No description provided for @mentorCaption.
  ///
  /// In zh, this message translates to:
  /// **'用心回应每一份信任'**
  String get mentorCaption;

  /// No description provided for @takingTopics.
  ///
  /// In zh, this message translates to:
  /// **'接受新话题'**
  String get takingTopics;

  /// No description provided for @timeCapsule.
  ///
  /// In zh, this message translates to:
  /// **'时光慢递'**
  String get timeCapsule;

  /// No description provided for @switchUser.
  ///
  /// In zh, this message translates to:
  /// **'切换到用户端'**
  String get switchUser;

  /// No description provided for @switchMentor.
  ///
  /// In zh, this message translates to:
  /// **'切换到导师端'**
  String get switchMentor;

  /// No description provided for @signOut.
  ///
  /// In zh, this message translates to:
  /// **'退出登录'**
  String get signOut;

  /// No description provided for @emptyCredentials.
  ///
  /// In zh, this message translates to:
  /// **'请输入手机号和密码'**
  String get emptyCredentials;

  /// No description provided for @passwordLogin.
  ///
  /// In zh, this message translates to:
  /// **'密码登录'**
  String get passwordLogin;

  /// No description provided for @phone.
  ///
  /// In zh, this message translates to:
  /// **'手机号'**
  String get phone;

  /// No description provided for @password.
  ///
  /// In zh, this message translates to:
  /// **'密码'**
  String get password;

  /// No description provided for @signingIn.
  ///
  /// In zh, this message translates to:
  /// **'正在登录…'**
  String get signingIn;

  /// No description provided for @signIn.
  ///
  /// In zh, this message translates to:
  /// **'进入悄悄说'**
  String get signIn;

  /// No description provided for @retry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get retry;

  /// No description provided for @previous.
  ///
  /// In zh, this message translates to:
  /// **'上一页'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In zh, this message translates to:
  /// **'下一页'**
  String get next;

  /// No description provided for @pageNumber.
  ///
  /// In zh, this message translates to:
  /// **'第 {page} 页'**
  String pageNumber(int page);

  /// No description provided for @cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In zh, this message translates to:
  /// **'确认'**
  String get confirm;

  /// No description provided for @missingTopic.
  ///
  /// In zh, this message translates to:
  /// **'请填写标题与正文'**
  String get missingTopic;

  /// No description provided for @title.
  ///
  /// In zh, this message translates to:
  /// **'标题'**
  String get title;

  /// No description provided for @notePrompt.
  ///
  /// In zh, this message translates to:
  /// **'写下此刻的想法与困扰'**
  String get notePrompt;

  /// No description provided for @category.
  ///
  /// In zh, this message translates to:
  /// **'话题分类'**
  String get category;

  /// No description provided for @mood.
  ///
  /// In zh, this message translates to:
  /// **'此刻心情'**
  String get mood;

  /// No description provided for @sealedOnly.
  ///
  /// In zh, this message translates to:
  /// **'仅自己私密封存'**
  String get sealedOnly;

  /// No description provided for @openToMentors.
  ///
  /// In zh, this message translates to:
  /// **'允许认证导师倾听回信'**
  String get openToMentors;

  /// No description provided for @submitting.
  ///
  /// In zh, this message translates to:
  /// **'正在提交…'**
  String get submitting;

  /// No description provided for @publish.
  ///
  /// In zh, this message translates to:
  /// **'发表悄悄话'**
  String get publish;

  /// No description provided for @mentorTopic.
  ///
  /// In zh, this message translates to:
  /// **'倾听话题'**
  String get mentorTopic;

  /// No description provided for @topicDetail.
  ///
  /// In zh, this message translates to:
  /// **'悄悄话详情'**
  String get topicDetail;

  /// No description provided for @followUp.
  ///
  /// In zh, this message translates to:
  /// **'补充倾诉'**
  String get followUp;

  /// No description provided for @replyFrom.
  ///
  /// In zh, this message translates to:
  /// **'{mentor}的回信'**
  String replyFrom(String mentor);

  /// No description provided for @rated.
  ///
  /// In zh, this message translates to:
  /// **'已评价 {score} 星'**
  String rated(Object score);

  /// No description provided for @stars.
  ///
  /// In zh, this message translates to:
  /// **'{score} 星'**
  String stars(Object score);

  /// No description provided for @replyMinimum.
  ///
  /// In zh, this message translates to:
  /// **'撰写回信（至少 {minimum} 字）'**
  String replyMinimum(int minimum);

  /// No description provided for @writeReply.
  ///
  /// In zh, this message translates to:
  /// **'撰写回信'**
  String get writeReply;

  /// No description provided for @confirmClose.
  ///
  /// In zh, this message translates to:
  /// **'结束这个话题？'**
  String get confirmClose;

  /// No description provided for @finish.
  ///
  /// In zh, this message translates to:
  /// **'结束'**
  String get finish;

  /// No description provided for @closeTopic.
  ///
  /// In zh, this message translates to:
  /// **'结束话题'**
  String get closeTopic;

  /// No description provided for @moodCheckin.
  ///
  /// In zh, this message translates to:
  /// **'今日心情晴雨表'**
  String get moodCheckin;

  /// No description provided for @pastWeek.
  ///
  /// In zh, this message translates to:
  /// **'近七日'**
  String get pastWeek;

  /// No description provided for @relaxCaption.
  ///
  /// In zh, this message translates to:
  /// **'慢下来深呼吸，把紧绷与烦闷轻轻卸在这里'**
  String get relaxCaption;

  /// No description provided for @relaxUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'暂无可用的解压工具'**
  String get relaxUnavailable;

  /// No description provided for @breathing.
  ///
  /// In zh, this message translates to:
  /// **'静心呼吸'**
  String get breathing;

  /// No description provided for @breathingEntryCaption.
  ///
  /// In zh, this message translates to:
  /// **'跟随节奏放慢呼吸，给自己片刻安静。'**
  String get breathingEntryCaption;

  /// No description provided for @inhale.
  ///
  /// In zh, this message translates to:
  /// **'轻轻吸气'**
  String get inhale;

  /// No description provided for @hold.
  ///
  /// In zh, this message translates to:
  /// **'屏住呼吸'**
  String get hold;

  /// No description provided for @exhale.
  ///
  /// In zh, this message translates to:
  /// **'慢慢呼气'**
  String get exhale;

  /// No description provided for @seconds.
  ///
  /// In zh, this message translates to:
  /// **'{count} 秒'**
  String seconds(int count);

  /// No description provided for @startBreathing.
  ///
  /// In zh, this message translates to:
  /// **'开始呼吸引导'**
  String get startBreathing;

  /// No description provided for @logBreathing.
  ///
  /// In zh, this message translates to:
  /// **'结束并记录'**
  String get logBreathing;

  /// No description provided for @finishBreathingTitle.
  ///
  /// In zh, this message translates to:
  /// **'结束这次呼吸练习？'**
  String get finishBreathingTitle;

  /// No description provided for @continueBreathing.
  ///
  /// In zh, this message translates to:
  /// **'继续练习'**
  String get continueBreathing;

  /// No description provided for @totalUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'累计时长暂不可用'**
  String get totalUnavailable;

  /// No description provided for @breathingTotal.
  ///
  /// In zh, this message translates to:
  /// **'累计静心 {count} 秒'**
  String breathingTotal(Object count);

  /// No description provided for @shredder.
  ///
  /// In zh, this message translates to:
  /// **'烦恼碎纸机'**
  String get shredder;

  /// No description provided for @shredderEntryCaption.
  ///
  /// In zh, this message translates to:
  /// **'写下此刻的烦恼，给自己留一点空间。'**
  String get shredderEntryCaption;

  /// No description provided for @shredPrivacy.
  ///
  /// In zh, this message translates to:
  /// **'提交后界面会清空。内容仅平台授权管理员可查阅。'**
  String get shredPrivacy;

  /// No description provided for @writeWorry.
  ///
  /// In zh, this message translates to:
  /// **'写下烦恼'**
  String get writeWorry;

  /// No description provided for @shred.
  ///
  /// In zh, this message translates to:
  /// **'投入碎纸机清零'**
  String get shred;

  /// No description provided for @worryCleared.
  ///
  /// In zh, this message translates to:
  /// **'已清空输入框'**
  String get worryCleared;

  /// No description provided for @writeAnotherWorry.
  ///
  /// In zh, this message translates to:
  /// **'再写一条'**
  String get writeAnotherWorry;

  /// No description provided for @warmQuote.
  ///
  /// In zh, this message translates to:
  /// **'暖心回响签'**
  String get warmQuote;

  /// No description provided for @newQuote.
  ///
  /// In zh, this message translates to:
  /// **'换一签'**
  String get newQuote;

  /// No description provided for @resonated.
  ///
  /// In zh, this message translates to:
  /// **'已共鸣'**
  String get resonated;

  /// No description provided for @resonate.
  ///
  /// In zh, this message translates to:
  /// **'有共鸣'**
  String get resonate;

  /// No description provided for @missingCapsule.
  ///
  /// In zh, this message translates to:
  /// **'请填写标题和信件正文'**
  String get missingCapsule;

  /// No description provided for @stillSealed.
  ///
  /// In zh, this message translates to:
  /// **'信件仍在封存中'**
  String get stillSealed;

  /// No description provided for @close.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get close;

  /// No description provided for @futureSelf.
  ///
  /// In zh, this message translates to:
  /// **'写给未来的自己'**
  String get futureSelf;

  /// No description provided for @futureCaption.
  ///
  /// In zh, this message translates to:
  /// **'写一封信封存给未来的自己'**
  String get futureCaption;

  /// No description provided for @letterTitle.
  ///
  /// In zh, this message translates to:
  /// **'信件标题'**
  String get letterTitle;

  /// No description provided for @letterBody.
  ///
  /// In zh, this message translates to:
  /// **'信件正文'**
  String get letterBody;

  /// No description provided for @sealDuration.
  ///
  /// In zh, this message translates to:
  /// **'封存时间'**
  String get sealDuration;

  /// No description provided for @days.
  ///
  /// In zh, this message translates to:
  /// **'{count} 天'**
  String days(int count);

  /// No description provided for @sealLetter.
  ///
  /// In zh, this message translates to:
  /// **'封存信件'**
  String get sealLetter;

  /// No description provided for @availableLetter.
  ///
  /// In zh, this message translates to:
  /// **'可拆阅'**
  String get availableLetter;

  /// No description provided for @sealedUntil.
  ///
  /// In zh, this message translates to:
  /// **'封存中 · {date}'**
  String sealedUntil(String date);

  /// No description provided for @catWork.
  ///
  /// In zh, this message translates to:
  /// **'工作学习'**
  String get catWork;

  /// No description provided for @catLove.
  ///
  /// In zh, this message translates to:
  /// **'亲密关系'**
  String get catLove;

  /// No description provided for @catFamily.
  ///
  /// In zh, this message translates to:
  /// **'家庭人际'**
  String get catFamily;

  /// No description provided for @catEmotion.
  ///
  /// In zh, this message translates to:
  /// **'情绪压力'**
  String get catEmotion;

  /// No description provided for @catGrowth.
  ///
  /// In zh, this message translates to:
  /// **'自我成长'**
  String get catGrowth;

  /// No description provided for @moodAnxious.
  ///
  /// In zh, this message translates to:
  /// **'焦虑'**
  String get moodAnxious;

  /// No description provided for @moodConfused.
  ///
  /// In zh, this message translates to:
  /// **'迷茫'**
  String get moodConfused;

  /// No description provided for @moodLow.
  ///
  /// In zh, this message translates to:
  /// **'低落'**
  String get moodLow;

  /// No description provided for @moodStressed.
  ///
  /// In zh, this message translates to:
  /// **'压力'**
  String get moodStressed;

  /// No description provided for @moodCalm.
  ///
  /// In zh, this message translates to:
  /// **'平静'**
  String get moodCalm;

  /// No description provided for @moodHappy.
  ///
  /// In zh, this message translates to:
  /// **'晴朗'**
  String get moodHappy;

  /// No description provided for @waitingReply.
  ///
  /// In zh, this message translates to:
  /// **'待首回'**
  String get waitingReply;

  /// No description provided for @replied.
  ///
  /// In zh, this message translates to:
  /// **'已回复'**
  String get replied;

  /// No description provided for @newFollowUp.
  ///
  /// In zh, this message translates to:
  /// **'有新追问'**
  String get newFollowUp;

  /// No description provided for @closedState.
  ///
  /// In zh, this message translates to:
  /// **'已结贴'**
  String get closedState;

  /// No description provided for @pendingReview.
  ///
  /// In zh, this message translates to:
  /// **'待评审'**
  String get pendingReview;

  /// No description provided for @approved.
  ///
  /// In zh, this message translates to:
  /// **'已送达'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In zh, this message translates to:
  /// **'需修改'**
  String get rejected;

  /// No description provided for @justNow.
  ///
  /// In zh, this message translates to:
  /// **'刚刚'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In zh, this message translates to:
  /// **'{count}分钟前'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In zh, this message translates to:
  /// **'{count}小时前'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In zh, this message translates to:
  /// **'{count}天前'**
  String daysAgo(int count);

  /// No description provided for @language.
  ///
  /// In zh, this message translates to:
  /// **'界面语言'**
  String get language;

  /// No description provided for @invalidCredentials.
  ///
  /// In zh, this message translates to:
  /// **'手机号或密码错误'**
  String get invalidCredentials;

  /// No description provided for @networkError.
  ///
  /// In zh, this message translates to:
  /// **'无法连接服务，请检查网络和服务地址'**
  String get networkError;

  /// No description provided for @timeout.
  ///
  /// In zh, this message translates to:
  /// **'连接超时，请重试'**
  String get timeout;

  /// No description provided for @invalidResponse.
  ///
  /// In zh, this message translates to:
  /// **'服务响应异常'**
  String get invalidResponse;

  /// No description provided for @requestError.
  ///
  /// In zh, this message translates to:
  /// **'请求未完成'**
  String get requestError;

  /// No description provided for @expired.
  ///
  /// In zh, this message translates to:
  /// **'请重新登录'**
  String get expired;

  /// No description provided for @forbidden.
  ///
  /// In zh, this message translates to:
  /// **'当前账号无权执行此操作'**
  String get forbidden;

  /// No description provided for @notFound.
  ///
  /// In zh, this message translates to:
  /// **'找不到该记录'**
  String get notFound;

  /// No description provided for @conflict.
  ///
  /// In zh, this message translates to:
  /// **'记录已更新，请刷新后重试'**
  String get conflict;

  /// No description provided for @serverError.
  ///
  /// In zh, this message translates to:
  /// **'服务暂不可用'**
  String get serverError;

  /// No description provided for @replyDelivered.
  ///
  /// In zh, this message translates to:
  /// **'你收到一封导师回信'**
  String get replyDelivered;

  /// No description provided for @replyDeliveredDetail.
  ///
  /// In zh, this message translates to:
  /// **'打开悄悄话查看回信'**
  String get replyDeliveredDetail;

  /// No description provided for @replyNeedsRevision.
  ///
  /// In zh, this message translates to:
  /// **'回信需要修改'**
  String get replyNeedsRevision;

  /// No description provided for @capsuleUnlocked.
  ///
  /// In zh, this message translates to:
  /// **'时光慢递到了'**
  String get capsuleUnlocked;

  /// No description provided for @capsuleUnlockedDetail.
  ///
  /// In zh, this message translates to:
  /// **'写给自己的信已经可以拆阅'**
  String get capsuleUnlockedDetail;

  /// No description provided for @poolAll.
  ///
  /// In zh, this message translates to:
  /// **'全部待处理'**
  String get poolAll;

  /// No description provided for @sealedTopicHint.
  ///
  /// In zh, this message translates to:
  /// **'正文仅你可见，导师话题池不会出现这条悄悄话。'**
  String get sealedTopicHint;

  /// No description provided for @openTopicHint.
  ///
  /// In zh, this message translates to:
  /// **'发表后，符合条件的导师可以在话题池看到这条悄悄话。'**
  String get openTopicHint;

  /// No description provided for @poolSearchAction.
  ///
  /// In zh, this message translates to:
  /// **'查询'**
  String get poolSearchAction;

  /// No description provided for @poolSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索标题、正文或脱敏代号'**
  String get poolSearch;

  /// No description provided for @poolRefresh.
  ///
  /// In zh, this message translates to:
  /// **'刷新'**
  String get poolRefresh;

  /// No description provided for @poolVisibility.
  ///
  /// In zh, this message translates to:
  /// **'仅显示向你开放且待首回或有新追问的话题。'**
  String get poolVisibility;

  /// No description provided for @filter.
  ///
  /// In zh, this message translates to:
  /// **'筛选'**
  String get filter;

  /// No description provided for @reset.
  ///
  /// In zh, this message translates to:
  /// **'重置'**
  String get reset;

  /// No description provided for @clear.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get clear;

  /// No description provided for @activeFilters.
  ///
  /// In zh, this message translates to:
  /// **'已选条件'**
  String get activeFilters;

  /// No description provided for @allCategories.
  ///
  /// In zh, this message translates to:
  /// **'全部分类'**
  String get allCategories;

  /// No description provided for @publishTime.
  ///
  /// In zh, this message translates to:
  /// **'发布时间'**
  String get publishTime;

  /// No description provided for @submitTime.
  ///
  /// In zh, this message translates to:
  /// **'提交时间'**
  String get submitTime;

  /// No description provided for @sortBy.
  ///
  /// In zh, this message translates to:
  /// **'排序方式'**
  String get sortBy;

  /// No description provided for @ratingFeedback.
  ///
  /// In zh, this message translates to:
  /// **'服务评分反馈'**
  String get ratingFeedback;

  /// No description provided for @filterLabelCategory.
  ///
  /// In zh, this message translates to:
  /// **'分类'**
  String get filterLabelCategory;

  /// No description provided for @filterLabelStatus.
  ///
  /// In zh, this message translates to:
  /// **'状态'**
  String get filterLabelStatus;

  /// No description provided for @filterLabelTime.
  ///
  /// In zh, this message translates to:
  /// **'时间'**
  String get filterLabelTime;

  /// No description provided for @filterLabelSort.
  ///
  /// In zh, this message translates to:
  /// **'排序'**
  String get filterLabelSort;

  /// No description provided for @filterLabelRating.
  ///
  /// In zh, this message translates to:
  /// **'评分'**
  String get filterLabelRating;

  /// No description provided for @allStatusLabel.
  ///
  /// In zh, this message translates to:
  /// **'全部状态'**
  String get allStatusLabel;

  /// No description provided for @followUpShort.
  ///
  /// In zh, this message translates to:
  /// **'有追问'**
  String get followUpShort;

  /// No description provided for @timeAll.
  ///
  /// In zh, this message translates to:
  /// **'全部时间'**
  String get timeAll;

  /// No description provided for @timeToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get timeToday;

  /// No description provided for @time3d.
  ///
  /// In zh, this message translates to:
  /// **'近3天'**
  String get time3d;

  /// No description provided for @time7d.
  ///
  /// In zh, this message translates to:
  /// **'近7天'**
  String get time7d;

  /// No description provided for @time30d.
  ///
  /// In zh, this message translates to:
  /// **'近30天'**
  String get time30d;

  /// No description provided for @sortLatest.
  ///
  /// In zh, this message translates to:
  /// **'最新发布'**
  String get sortLatest;

  /// No description provided for @sortActive.
  ///
  /// In zh, this message translates to:
  /// **'最新活跃'**
  String get sortActive;

  /// No description provided for @sortEarliest.
  ///
  /// In zh, this message translates to:
  /// **'最早发布'**
  String get sortEarliest;

  /// No description provided for @sortUrgent.
  ///
  /// In zh, this message translates to:
  /// **'紧急优先'**
  String get sortUrgent;

  /// No description provided for @ratingAll.
  ///
  /// In zh, this message translates to:
  /// **'全部评分'**
  String get ratingAll;

  /// No description provided for @ratingRated.
  ///
  /// In zh, this message translates to:
  /// **'已获评分'**
  String get ratingRated;

  /// No description provided for @ratingUnrated.
  ///
  /// In zh, this message translates to:
  /// **'待评价'**
  String get ratingUnrated;

  /// No description provided for @ratingHigh.
  ///
  /// In zh, this message translates to:
  /// **'4~5星好评'**
  String get ratingHigh;

  /// No description provided for @ratingLow.
  ///
  /// In zh, this message translates to:
  /// **'1~3星待改进'**
  String get ratingLow;

  /// No description provided for @replySearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索回信内容、话题标题或编号'**
  String get replySearch;

  /// No description provided for @allStatus.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get allStatus;

  /// No description provided for @topicSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索悄悄话标题或内容'**
  String get topicSearch;

  /// No description provided for @mentorSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索导师姓名、擅长领域或简介'**
  String get mentorSearch;

  /// No description provided for @capsuleSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索信件标题或已开启正文'**
  String get capsuleSearch;

  /// No description provided for @acceptingOpen.
  ///
  /// In zh, this message translates to:
  /// **'接单中'**
  String get acceptingOpen;

  /// No description provided for @acceptingPaused.
  ///
  /// In zh, this message translates to:
  /// **'休息中'**
  String get acceptingPaused;

  /// No description provided for @sortRating.
  ///
  /// In zh, this message translates to:
  /// **'综合评分'**
  String get sortRating;

  /// No description provided for @sortReplies.
  ///
  /// In zh, this message translates to:
  /// **'回复最多'**
  String get sortReplies;

  /// No description provided for @capsuleSealed.
  ///
  /// In zh, this message translates to:
  /// **'封存中'**
  String get capsuleSealed;

  /// No description provided for @capsuleUnlockedStatus.
  ///
  /// In zh, this message translates to:
  /// **'已开启'**
  String get capsuleUnlockedStatus;

  /// No description provided for @unread.
  ///
  /// In zh, this message translates to:
  /// **'未读'**
  String get unread;

  /// No description provided for @read.
  ///
  /// In zh, this message translates to:
  /// **'已读'**
  String get read;

  /// No description provided for @noCapsules.
  ///
  /// In zh, this message translates to:
  /// **'还没有封存的时光信件'**
  String get noCapsules;

  /// No description provided for @filterTitle.
  ///
  /// In zh, this message translates to:
  /// **'筛选条件'**
  String get filterTitle;

  /// No description provided for @confirmFilter.
  ///
  /// In zh, this message translates to:
  /// **'确认筛选'**
  String get confirmFilter;

  /// No description provided for @mentorFallbackInitial.
  ///
  /// In zh, this message translates to:
  /// **'导'**
  String get mentorFallbackInitial;

  /// No description provided for @userFallbackInitial.
  ///
  /// In zh, this message translates to:
  /// **'心'**
  String get userFallbackInitial;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
