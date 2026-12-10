// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get brand => 'HeartNote';

  @override
  String get mentorBrand => 'HeartNote · Mentor';

  @override
  String get welcome => 'Some things are just for you to share here.';

  @override
  String get topics => 'My notes';

  @override
  String get topicPool => 'Topic pool';

  @override
  String get replies => 'My replies';

  @override
  String get mentors => 'Mentors';

  @override
  String get relax => 'Unwind';

  @override
  String get mentorCenter => 'Mentor profile';

  @override
  String get myAccount => 'My account';

  @override
  String get notifications => 'Notifications';

  @override
  String get compose => 'Write a note';

  @override
  String get writeNote => 'New note';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get emptyPool => 'No topics to review yet';

  @override
  String get emptyTopics => 'You have not written any notes yet.';

  @override
  String get listen => 'Awaiting a reply';

  @override
  String get privateListener => 'Please respond gently. Authors are anonymous.';

  @override
  String get userSlogan =>
      'Share at your own pace. Your feelings deserve care.';

  @override
  String get privateSeal => 'Private';

  @override
  String get noReplies => 'No replies yet';

  @override
  String get reviewFeedback => 'Track your replies and review feedback.';

  @override
  String get editReply => 'Edit reply';

  @override
  String get resubmitReply => 'Edit and resubmit';

  @override
  String get noMentors => 'No mentors available';

  @override
  String get listeningMentors => 'Listening mentors';

  @override
  String get mentorCaption => 'Here to listen with care.';

  @override
  String get takingTopics => 'Accept new topics';

  @override
  String get timeCapsule => 'Time capsule';

  @override
  String get switchUser => 'Switch to user mode';

  @override
  String get switchMentor => 'Switch to mentor mode';

  @override
  String get signOut => 'Sign out';

  @override
  String get emptyCredentials => 'Enter your phone number and password.';

  @override
  String get passwordLogin => 'Sign in with password';

  @override
  String get phone => 'Phone number';

  @override
  String get password => 'Password';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get signIn => 'Sign in';

  @override
  String get retry => 'Retry';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String pageNumber(int page) {
    return 'Page $page';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get missingTopic => 'Enter both a title and your note.';

  @override
  String get title => 'Title';

  @override
  String get notePrompt => 'Write what is on your mind';

  @override
  String get category => 'Topic category';

  @override
  String get mood => 'Current mood';

  @override
  String get sealedOnly => 'Keep this private';

  @override
  String get openToMentors => 'Allow mentor replies';

  @override
  String get submitting => 'Submitting…';

  @override
  String get publish => 'Publish note';

  @override
  String get mentorTopic => 'Topic to review';

  @override
  String get topicDetail => 'Note details';

  @override
  String get followUp => 'Add a follow-up';

  @override
  String replyFrom(String mentor) {
    return 'Reply from $mentor';
  }

  @override
  String rated(Object score) {
    return 'Rated $score stars';
  }

  @override
  String stars(Object score) {
    return '$score stars';
  }

  @override
  String replyMinimum(int minimum) {
    return 'Write a reply (at least $minimum characters)';
  }

  @override
  String get writeReply => 'Write reply';

  @override
  String get confirmClose => 'Close this topic?';

  @override
  String get finish => 'Close';

  @override
  String get closeTopic => 'Close topic';

  @override
  String get moodCheckin => 'Today’s mood check-in';

  @override
  String get pastWeek => 'Past seven days';

  @override
  String get relaxCaption => 'Take a slow breath and relax for a moment.';

  @override
  String get relaxUnavailable => 'No relaxation tools are available.';

  @override
  String get breathing => 'Calm breathing';

  @override
  String get breathingEntryCaption =>
      'Follow a gentle rhythm and take a quiet moment for yourself.';

  @override
  String get inhale => 'Breathe in gently';

  @override
  String get hold => 'Hold your breath';

  @override
  String get exhale => 'Breathe out slowly';

  @override
  String seconds(int count) {
    return '$count sec';
  }

  @override
  String get startBreathing => 'Start breathing exercise';

  @override
  String get logBreathing => 'Finish and log';

  @override
  String get finishBreathingTitle => 'End this breathing exercise?';

  @override
  String get continueBreathing => 'Continue breathing';

  @override
  String get totalUnavailable => 'Total time is unavailable';

  @override
  String breathingTotal(Object count) {
    return '$count seconds of calm breathing';
  }

  @override
  String get shredder => 'Worry shredder';

  @override
  String get shredderEntryCaption =>
      'Write down what’s on your mind and give yourself a little space.';

  @override
  String get shredPrivacy =>
      'The form clears after submission. Authorized administrators can review its contents.';

  @override
  String get writeWorry => 'Write down a worry';

  @override
  String get shred => 'Shred this worry';

  @override
  String get worryCleared => 'Your draft has been cleared';

  @override
  String get writeAnotherWorry => 'Write another worry';

  @override
  String get warmQuote => 'A kind thought';

  @override
  String get newQuote => 'Show another';

  @override
  String get resonated => 'Resonated';

  @override
  String get resonate => 'This resonates';

  @override
  String get missingCapsule => 'Enter a title and the contents of your letter.';

  @override
  String get stillSealed => 'This letter is still sealed';

  @override
  String get close => 'Close';

  @override
  String get futureSelf => 'Write to your future self';

  @override
  String get futureCaption => 'Seal a letter for your future self.';

  @override
  String get letterTitle => 'Letter title';

  @override
  String get letterBody => 'Letter contents';

  @override
  String get sealDuration => 'Seal duration';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get sealLetter => 'Seal letter';

  @override
  String get availableLetter => 'Ready to read';

  @override
  String sealedUntil(String date) {
    return 'Sealed until $date';
  }

  @override
  String get catWork => 'Work and study';

  @override
  String get catLove => 'Relationships';

  @override
  String get catFamily => 'Family and friends';

  @override
  String get catEmotion => 'Emotional stress';

  @override
  String get catGrowth => 'Personal growth';

  @override
  String get moodAnxious => 'Anxious';

  @override
  String get moodConfused => 'Unsure';

  @override
  String get moodLow => 'Low';

  @override
  String get moodStressed => 'Stressed';

  @override
  String get moodCalm => 'Calm';

  @override
  String get moodHappy => 'Happy';

  @override
  String get waitingReply => 'Awaiting first reply';

  @override
  String get replied => 'Replied';

  @override
  String get newFollowUp => 'New follow-up';

  @override
  String get closedState => 'Closed';

  @override
  String get pendingReview => 'Pending review';

  @override
  String get approved => 'Delivered';

  @override
  String get rejected => 'Needs revision';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get language => 'App language';

  @override
  String get invalidCredentials => 'Incorrect phone number or password.';

  @override
  String get networkError =>
      'Could not connect. Check the network and service address.';

  @override
  String get timeout => 'The request timed out. Try again.';

  @override
  String get invalidResponse => 'The service returned an unexpected response.';

  @override
  String get requestError => 'The request could not be completed.';

  @override
  String get expired => 'Please sign in again.';

  @override
  String get forbidden => 'This action is unavailable for your account.';

  @override
  String get notFound => 'The requested record could not be found.';

  @override
  String get conflict => 'The record has changed. Refresh and try again.';

  @override
  String get serverError => 'The service is temporarily unavailable.';

  @override
  String get replyDelivered => 'You received a mentor reply';

  @override
  String get replyDeliveredDetail => 'Open your note to read the reply.';

  @override
  String get replyNeedsRevision => 'Your reply needs revision';

  @override
  String get capsuleUnlocked => 'Your time capsule is ready';

  @override
  String get capsuleUnlockedDetail => 'You can now read your letter.';

  @override
  String get poolAll => 'All pending';

  @override
  String get sealedTopicHint =>
      'You alone can read this note. It will stay out of the mentor pool.';

  @override
  String get openTopicHint =>
      'Eligible mentors can find this note in their topic pool after you publish it.';

  @override
  String get poolSearchAction => 'Search';

  @override
  String get poolSearch => 'Search title, text or anonymous ID';

  @override
  String get poolRefresh => 'Refresh';

  @override
  String get poolVisibility =>
      'Only visible topics awaiting replies or follow-ups are listed.';

  @override
  String get filter => 'Filter';

  @override
  String get reset => 'Reset';

  @override
  String get clear => 'Clear';

  @override
  String get activeFilters => 'Active filters';

  @override
  String get allCategories => 'All categories';

  @override
  String get publishTime => 'Published';

  @override
  String get submitTime => 'Submitted';

  @override
  String get sortBy => 'Sort by';

  @override
  String get ratingFeedback => 'Rating feedback';

  @override
  String get filterLabelCategory => 'Type';

  @override
  String get filterLabelStatus => 'State';

  @override
  String get filterLabelTime => 'Time';

  @override
  String get filterLabelSort => 'Sort';

  @override
  String get filterLabelRating => 'Rate';

  @override
  String get allStatusLabel => 'All statuses';

  @override
  String get followUpShort => 'Follow-up';

  @override
  String get timeAll => 'All time';

  @override
  String get timeToday => 'Today';

  @override
  String get time3d => 'Past 3 days';

  @override
  String get time7d => 'Past 7 days';

  @override
  String get time30d => 'Past 30 days';

  @override
  String get sortLatest => 'Newest';

  @override
  String get sortActive => 'Latest active';

  @override
  String get sortEarliest => 'Oldest first';

  @override
  String get sortUrgent => 'Urgent first';

  @override
  String get ratingAll => 'All ratings';

  @override
  String get ratingRated => 'Rated';

  @override
  String get ratingUnrated => 'Unrated';

  @override
  String get ratingHigh => '4–5 stars';

  @override
  String get ratingLow => '1–3 stars';

  @override
  String get replySearch => 'Search replies, topic title or ID';

  @override
  String get allStatus => 'All';

  @override
  String get topicSearch => 'Search note title or content';

  @override
  String get mentorSearch => 'Search mentor name, specialty or bio';

  @override
  String get capsuleSearch => 'Search letter title or unlocked text';

  @override
  String get acceptingOpen => 'Accepting';

  @override
  String get acceptingPaused => 'Resting';

  @override
  String get sortRating => 'Top rated';

  @override
  String get sortReplies => 'Most replies';

  @override
  String get capsuleSealed => 'Sealed';

  @override
  String get capsuleUnlockedStatus => 'Unlocked';

  @override
  String get unread => 'Unread';

  @override
  String get read => 'Read';

  @override
  String get noCapsules => 'No sealed letters yet';

  @override
  String get filterTitle => 'Filter options';

  @override
  String get confirmFilter => 'Apply filters';

  @override
  String get mentorFallbackInitial => 'M';

  @override
  String get userFallbackInitial => 'H';
}
