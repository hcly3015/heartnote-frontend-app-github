// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get brand => '悄悄说';

  @override
  String get mentorBrand => '悄悄说 · 导师端';

  @override
  String get welcome => '有些话不必说给所有人听，留在这里就好';

  @override
  String get topics => '心事';

  @override
  String get topicPool => '话题池';

  @override
  String get replies => '回信记录';

  @override
  String get mentors => '导师';

  @override
  String get relax => '轻解压';

  @override
  String get mentorCenter => '导师中心';

  @override
  String get myAccount => '我的';

  @override
  String get notifications => '消息';

  @override
  String get compose => '写下悄悄话';

  @override
  String get writeNote => '写悄悄话';

  @override
  String get noNotifications => '暂无消息';

  @override
  String get emptyPool => '暂无待倾听话题';

  @override
  String get emptyTopics => '还没有写下的悄悄话';

  @override
  String get listen => '待倾听心声';

  @override
  String get privateListener => '倾诉者身份已脱敏，请温和回应';

  @override
  String get userSlogan => '把心事轻轻放下，每一次倾诉都会被温柔守候';

  @override
  String get privateSeal => '私密封存';

  @override
  String get noReplies => '暂无回信';

  @override
  String get reviewFeedback => '查看回信进度与评审反馈';

  @override
  String get editReply => '修改回信';

  @override
  String get resubmitReply => '修改并重新提交';

  @override
  String get noMentors => '暂无认证导师';

  @override
  String get listeningMentors => '倾听导师';

  @override
  String get mentorCaption => '用心回应每一份信任';

  @override
  String get takingTopics => '接受新话题';

  @override
  String get timeCapsule => '时光慢递';

  @override
  String get switchUser => '切换到用户端';

  @override
  String get switchMentor => '切换到导师端';

  @override
  String get signOut => '退出登录';

  @override
  String get emptyCredentials => '请输入手机号和密码';

  @override
  String get passwordLogin => '密码登录';

  @override
  String get phone => '手机号';

  @override
  String get password => '密码';

  @override
  String get signingIn => '正在登录…';

  @override
  String get signIn => '进入悄悄说';

  @override
  String get retry => '重试';

  @override
  String get previous => '上一页';

  @override
  String get next => '下一页';

  @override
  String pageNumber(int page) {
    return '第 $page 页';
  }

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确认';

  @override
  String get missingTopic => '请填写标题与正文';

  @override
  String get title => '标题';

  @override
  String get notePrompt => '写下此刻的想法与困扰';

  @override
  String get category => '话题分类';

  @override
  String get mood => '此刻心情';

  @override
  String get sealedOnly => '仅自己私密封存';

  @override
  String get openToMentors => '允许认证导师倾听回信';

  @override
  String get submitting => '正在提交…';

  @override
  String get publish => '发表悄悄话';

  @override
  String get mentorTopic => '倾听话题';

  @override
  String get topicDetail => '悄悄话详情';

  @override
  String get followUp => '补充倾诉';

  @override
  String replyFrom(String mentor) {
    return '$mentor的回信';
  }

  @override
  String rated(Object score) {
    return '已评价 $score 星';
  }

  @override
  String stars(Object score) {
    return '$score 星';
  }

  @override
  String replyMinimum(int minimum) {
    return '撰写回信（至少 $minimum 字）';
  }

  @override
  String get writeReply => '撰写回信';

  @override
  String get confirmClose => '结束这个话题？';

  @override
  String get finish => '结束';

  @override
  String get closeTopic => '结束话题';

  @override
  String get moodCheckin => '今日心情晴雨表';

  @override
  String get pastWeek => '近七日';

  @override
  String get relaxCaption => '慢下来深呼吸，把紧绷与烦闷轻轻卸在这里';

  @override
  String get relaxUnavailable => '暂无可用的解压工具';

  @override
  String get breathing => '静心呼吸';

  @override
  String get breathingEntryCaption => '跟随节奏放慢呼吸，给自己片刻安静。';

  @override
  String get inhale => '轻轻吸气';

  @override
  String get hold => '屏住呼吸';

  @override
  String get exhale => '慢慢呼气';

  @override
  String seconds(int count) {
    return '$count 秒';
  }

  @override
  String get startBreathing => '开始呼吸引导';

  @override
  String get logBreathing => '结束并记录';

  @override
  String get finishBreathingTitle => '结束这次呼吸练习？';

  @override
  String get continueBreathing => '继续练习';

  @override
  String get totalUnavailable => '累计时长暂不可用';

  @override
  String breathingTotal(Object count) {
    return '累计静心 $count 秒';
  }

  @override
  String get shredder => '烦恼碎纸机';

  @override
  String get shredderEntryCaption => '写下此刻的烦恼，给自己留一点空间。';

  @override
  String get shredPrivacy => '提交后界面会清空。内容仅平台授权管理员可查阅。';

  @override
  String get writeWorry => '写下烦恼';

  @override
  String get shred => '投入碎纸机清零';

  @override
  String get worryCleared => '已清空输入框';

  @override
  String get writeAnotherWorry => '再写一条';

  @override
  String get warmQuote => '暖心回响签';

  @override
  String get newQuote => '换一签';

  @override
  String get resonated => '已共鸣';

  @override
  String get resonate => '有共鸣';

  @override
  String get missingCapsule => '请填写标题和信件正文';

  @override
  String get stillSealed => '信件仍在封存中';

  @override
  String get close => '关闭';

  @override
  String get futureSelf => '写给未来的自己';

  @override
  String get futureCaption => '写一封信封存给未来的自己';

  @override
  String get letterTitle => '信件标题';

  @override
  String get letterBody => '信件正文';

  @override
  String get sealDuration => '封存时间';

  @override
  String days(int count) {
    return '$count 天';
  }

  @override
  String get sealLetter => '封存信件';

  @override
  String get availableLetter => '可拆阅';

  @override
  String sealedUntil(String date) {
    return '封存中 · $date';
  }

  @override
  String get catWork => '工作学习';

  @override
  String get catLove => '亲密关系';

  @override
  String get catFamily => '家庭人际';

  @override
  String get catEmotion => '情绪压力';

  @override
  String get catGrowth => '自我成长';

  @override
  String get moodAnxious => '焦虑';

  @override
  String get moodConfused => '迷茫';

  @override
  String get moodLow => '低落';

  @override
  String get moodStressed => '压力';

  @override
  String get moodCalm => '平静';

  @override
  String get moodHappy => '晴朗';

  @override
  String get waitingReply => '待首回';

  @override
  String get replied => '已回复';

  @override
  String get newFollowUp => '有新追问';

  @override
  String get closedState => '已结贴';

  @override
  String get pendingReview => '待评审';

  @override
  String get approved => '已送达';

  @override
  String get rejected => '需修改';

  @override
  String get justNow => '刚刚';

  @override
  String minutesAgo(int count) {
    return '$count分钟前';
  }

  @override
  String hoursAgo(int count) {
    return '$count小时前';
  }

  @override
  String daysAgo(int count) {
    return '$count天前';
  }

  @override
  String get language => '界面语言';

  @override
  String get invalidCredentials => '手机号或密码错误';

  @override
  String get networkError => '无法连接服务，请检查网络和服务地址';

  @override
  String get timeout => '连接超时，请重试';

  @override
  String get invalidResponse => '服务响应异常';

  @override
  String get requestError => '请求未完成';

  @override
  String get expired => '请重新登录';

  @override
  String get forbidden => '当前账号无权执行此操作';

  @override
  String get notFound => '找不到该记录';

  @override
  String get conflict => '记录已更新，请刷新后重试';

  @override
  String get serverError => '服务暂不可用';

  @override
  String get replyDelivered => '你收到一封导师回信';

  @override
  String get replyDeliveredDetail => '打开悄悄话查看回信';

  @override
  String get replyNeedsRevision => '回信需要修改';

  @override
  String get capsuleUnlocked => '时光慢递到了';

  @override
  String get capsuleUnlockedDetail => '写给自己的信已经可以拆阅';

  @override
  String get poolAll => '全部待处理';

  @override
  String get sealedTopicHint => '正文仅你可见，导师话题池不会出现这条悄悄话。';

  @override
  String get openTopicHint => '发表后，符合条件的导师可以在话题池看到这条悄悄话。';

  @override
  String get poolSearchAction => '查询';

  @override
  String get poolSearch => '搜索标题、正文或脱敏代号';

  @override
  String get poolRefresh => '刷新';

  @override
  String get poolVisibility => '仅显示向你开放且待首回或有新追问的话题。';

  @override
  String get filter => '筛选';

  @override
  String get reset => '重置';

  @override
  String get clear => '清空';

  @override
  String get activeFilters => '已选条件';

  @override
  String get allCategories => '全部分类';

  @override
  String get publishTime => '发布时间';

  @override
  String get submitTime => '提交时间';

  @override
  String get sortBy => '排序方式';

  @override
  String get ratingFeedback => '服务评分反馈';

  @override
  String get filterLabelCategory => '分类';

  @override
  String get filterLabelStatus => '状态';

  @override
  String get filterLabelTime => '时间';

  @override
  String get filterLabelSort => '排序';

  @override
  String get filterLabelRating => '评分';

  @override
  String get allStatusLabel => '全部状态';

  @override
  String get followUpShort => '有追问';

  @override
  String get timeAll => '全部时间';

  @override
  String get timeToday => '今天';

  @override
  String get time3d => '近3天';

  @override
  String get time7d => '近7天';

  @override
  String get time30d => '近30天';

  @override
  String get sortLatest => '最新发布';

  @override
  String get sortActive => '最新活跃';

  @override
  String get sortEarliest => '最早发布';

  @override
  String get sortUrgent => '紧急优先';

  @override
  String get ratingAll => '全部评分';

  @override
  String get ratingRated => '已获评分';

  @override
  String get ratingUnrated => '待评价';

  @override
  String get ratingHigh => '4~5星好评';

  @override
  String get ratingLow => '1~3星待改进';

  @override
  String get replySearch => '搜索回信内容、话题标题或编号';

  @override
  String get allStatus => '全部';

  @override
  String get topicSearch => '搜索悄悄话标题或内容';

  @override
  String get mentorSearch => '搜索导师姓名、擅长领域或简介';

  @override
  String get capsuleSearch => '搜索信件标题或已开启正文';

  @override
  String get acceptingOpen => '接单中';

  @override
  String get acceptingPaused => '休息中';

  @override
  String get sortRating => '综合评分';

  @override
  String get sortReplies => '回复最多';

  @override
  String get capsuleSealed => '封存中';

  @override
  String get capsuleUnlockedStatus => '已开启';

  @override
  String get unread => '未读';

  @override
  String get read => '已读';

  @override
  String get noCapsules => '还没有封存的时光信件';

  @override
  String get filterTitle => '筛选条件';

  @override
  String get confirmFilter => '确认筛选';

  @override
  String get mentorFallbackInitial => '导';

  @override
  String get userFallbackInitial => '心';
}
