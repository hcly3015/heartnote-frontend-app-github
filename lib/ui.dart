import 'package:tdesign_flutter/tdesign_flutter.dart';

import 'api.dart';
import 'l10n/app_localizations.dart';
import 'strings.dart';

// 暖陶红、纸色和信笺白。
const clay = Color(0xffc86a4b);
const clayHover = Color(0xffb45b3e);
const claySoft = Color(0xfffaf0ec);
const clayBorder = Color(0xffe8c6b9);
const paper = Color(0xfff4f0ea);
const creamSurface = Color(0xfff6f5f2);
const surface = Color(0xffffffff);
const subtle = Color(0xfff0ece6);
const hairline = Color(0xffe6dfd6);
const hairlineStrong = Color(0xffd6cec4);

const ink = Color(0xff24201e);
const inkSecondary = Color(0xff544d49);
const inkMuted = Color(0xff8a817c);

/// 可扩展的多语言选项列表（未来新增语言只需在此处追加）
const List<(String, String)> kSupportedLanguages = [
  ('zh', '简体中文'),
  ('en', 'English'),
];

const successColor = Color(0xff2f7d57);
const successSoft = Color(0xffeef7f2);
const goldColor = Color(0xffa66e38);
const goldSoft = Color(0xfff9f2ea);
const dangerColor = Color(0xffc94a4a);
const dangerSoft = Color(0xfffcf0f0);
const dangerBorder = Color(0xffedc7c7);

/// 统一 4 / 8 / 12 / 16 / 20 / 24 / 32px 移动端间距体系
abstract final class Space {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
}

/// 输入、按钮、卡片和主视觉的圆角。
abstract final class Radii {
  static const double sm = 10;
  static const double md = 12;
  static const double lg = 18;
  static const double xl = 24;
}

/// 统一按钮与工具栏控件高度规范
const double kToolbarControlHeight = 36;
const double kPrimaryButtonHeight = 46;

/// 判断是否为 PC / 平板宽屏布局断点
bool isWideScreen(double width) => width >= 760;

/// 判断是否为 PC 大屏展开侧边栏断点
bool isDesktopExpanded(double width) => width >= 1100;

/// 构建全端（Android / iOS / PC）统一的纯正扁平化 ThemeData
ThemeData buildFlatTheme() {
  final scheme = ColorScheme.light(
    primary: clay,
    onPrimary: Colors.white,
    primaryContainer: claySoft,
    onPrimaryContainer: clayHover,
    secondary: goldColor,
    onSecondary: Colors.white,
    secondaryContainer: goldSoft,
    onSecondaryContainer: goldColor,
    surface: surface,
    onSurface: ink,
    surfaceContainerHighest: subtle,
    onSurfaceVariant: inkSecondary,
    outline: hairlineStrong,
    outlineVariant: hairline,
    error: dangerColor,
    onError: Colors.white,
    errorContainer: dangerSoft,
    onErrorContainer: dangerColor,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: creamSurface,
    canvasColor: surface,
    visualDensity: VisualDensity.standard,
    extensions: const <ThemeExtension<dynamic>>[
      TSearchBarThemeData(
        height: 34,
        inputBackgroundColor: surface,
        contentPadding: EdgeInsets.symmetric(horizontal: 10),
        textStyle: TextStyle(fontSize: 13, color: ink, height: 1.25),
        hintStyle: TextStyle(fontSize: 13, color: inkMuted, height: 1.25),
        searchIconTheme: IconThemeData(size: 15, color: inkMuted),
        clearIconTheme: IconThemeData(size: 15, color: inkMuted),
        actionTextStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: clay,
        ),
        actionGap: 8,
      ),
    ],
    dividerTheme: const DividerThemeData(
      color: hairline,
      thickness: 1,
      space: 1,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: paper,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 56,
      titleSpacing: Space.md,
      centerTitle: false,
      shape: Border(bottom: BorderSide(color: hairline)),
      titleTextStyle: TextStyle(
        color: ink,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        height: 1.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
        side: const BorderSide(color: hairline, width: 1),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: ink,
        height: 1.35,
      ),
      contentTextStyle: const TextStyle(
        fontSize: 14.5,
        color: inkSecondary,
        height: 1.6,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.xl),
        side: const BorderSide(color: hairline, width: 1),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: const BorderSide(color: hairline, width: 1),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 13.5,
        height: 1.45,
      ),
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: creamSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      labelStyle: const TextStyle(color: inkMuted, fontSize: 14, height: 1.3),
      floatingLabelStyle: const TextStyle(
        color: clay,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      hintStyle: const TextStyle(color: inkMuted, fontSize: 14, height: 1.4),
      counterStyle: const TextStyle(color: inkMuted, fontSize: 11.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: const BorderSide(color: hairline, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: const BorderSide(color: hairline, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: const BorderSide(color: clay, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: const BorderSide(color: dangerColor, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: const BorderSide(color: dangerColor, width: 1.5),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: inkSecondary,
        backgroundColor: surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        minimumSize: const Size(0, kPrimaryButtonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        side: const BorderSide(color: hairlineStrong, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
        ),
        textStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          height: 1.2,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: clay,
        minimumSize: const Size(0, kToolbarControlHeight),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
        ),
        textStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          height: 1.2,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: paper,
      selectedColor: claySoft,
      disabledColor: subtle,
      elevation: 0,
      pressElevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      side: WidgetStateBorderSide.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const BorderSide(color: clay, width: 1);
        }
        return const BorderSide(color: hairline, width: 1);
      }),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      labelStyle: const TextStyle(
        color: inkSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.25,
      ),
      secondaryLabelStyle: const TextStyle(
        color: clay,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.25,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        minimumSize: const WidgetStatePropertyAll(Size(0, 38)),
        side: const WidgetStatePropertyAll(BorderSide(color: hairlineStrong)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sm)),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? claySoft : surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? clay : inkSecondary,
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? clay : hairlineStrong,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      height: 64,
      labelPadding: const EdgeInsets.only(top: 2),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      indicatorColor: claySoft,
      indicatorShape: const StadiumBorder(),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected)
              ? clayHover
              : inkSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11.5,
          height: 1.2,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? clayHover
              : inkSecondary,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: surface,
      elevation: 0,
      indicatorColor: claySoft,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      selectedIconTheme: const IconThemeData(color: clay, size: 22),
      unselectedIconTheme: const IconThemeData(color: inkMuted, size: 22),
      selectedLabelTextStyle: const TextStyle(
        color: clay,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle: const TextStyle(
        color: inkSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    ),
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: ink,
        height: 1.25,
        letterSpacing: -0.3,
      ),
      headlineMedium: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        color: ink,
        height: 1.3,
        letterSpacing: -0.2,
      ),
      headlineSmall: TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w600,
        color: ink,
        height: 1.35,
        letterSpacing: -0.1,
      ),
      titleLarge: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: ink,
        height: 1.35,
      ),
      titleMedium: TextStyle(
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        color: ink,
        height: 1.4,
      ),
      titleSmall: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: inkSecondary,
        height: 1.4,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: ink,
        height: 1.68,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        color: inkSecondary,
        height: 1.58,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: inkMuted,
        height: 1.45,
      ),
      labelLarge: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: ink,
        height: 1.25,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: inkSecondary,
        height: 1.25,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: inkMuted,
        height: 1.2,
      ),
    ),
  );
}

String languageDisplayName(String code) {
  for (final item in kSupportedLanguages) {
    if (item.$1 == code) return item.$2;
  }
  return kSupportedLanguages.first.$2;
}

class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context).languageCode;
    return PopupMenuButton<String>(
      icon: const Icon(Icons.language_outlined, color: inkSecondary, size: 21),
      tooltip: context.l10n.language,
      initialValue: current,
      onSelected: onChanged,
      itemBuilder: (_) => _languageOptions(current),
    );
  }
}

List<PopupMenuEntry<String>> _languageOptions(String current) => [
  for (final (code, label) in kSupportedLanguages)
    PopupMenuItem(
      value: code,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          if (current == code) ...[
            const SizedBox(width: Space.xs),
            const Icon(Icons.check_rounded, size: 16, color: clay),
          ],
        ],
      ),
    ),
];

/// 登录页顶部的语言下拉菜单。
class LanguagePill extends StatelessWidget {
  const LanguagePill({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context).languageCode;
    return PopupMenuButton<String>(
      tooltip: context.l10n.language,
      initialValue: current,
      onSelected: onChanged,
      itemBuilder: (_) => _languageOptions(current),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: hairline, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language_outlined, size: 15, color: inkSecondary),
            const SizedBox(width: 5),
            Text(
              languageDisplayName(current),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: inkSecondary,
                height: 1.2,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// 信封徽章。
class WaxSealMark extends StatelessWidget {
  const WaxSealMark({
    super.key,
    this.size = 60,
    this.icon = Icons.mail_outline_rounded,
  });

  final double size;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: clay,
      borderRadius: BorderRadius.circular(size * 0.28),
    ),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.2),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: Colors.white, size: size * 0.44),
    ),
  );
}

class CopyNote extends StatelessWidget {
  const CopyNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.xs),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );
}

/// 分组小标题，用于详情页、表单页和个人中心建立清晰的视觉层次
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.padding});

  final String text;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding ?? const EdgeInsets.only(top: Space.xxs, bottom: Space.xs),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: inkMuted,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    ),
  );
}

/// 纯扁平 1px 描边白色信笺卡片（零投影、零渐变，支持 3px 左侧暖陶书签标识与整卡水波纹裁切）
class Board extends StatelessWidget {
  const Board({
    super.key,
    required this.child,
    this.padding,
    this.color = surface,
    this.borderColor = hairline,
    this.borderRadius = Radii.lg,
    this.accentColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color color;
  final Color borderColor;
  final double borderRadius;
  final Color? accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget inner = Padding(
      padding: padding ?? const EdgeInsets.all(Space.md),
      child: child,
    );
    if (accentColor != null) {
      inner = DecoratedBox(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: accentColor!, width: 3)),
        ),
        child: inner,
      );
    }
    return Material(
      color: color,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: BorderSide(color: borderColor, width: 1),
      ),
      child: onTap == null
          ? inner
          : InkWell(
              onTap: onTap,
              splashColor: claySoft,
              highlightColor: creamSurface,
              child: inner,
            ),
    );
  }
}

/// 扁平头像徽章（用于导师名录、回信卡片、个人中心）
class AvatarBadge extends StatelessWidget {
  const AvatarBadge(
    this.initial, {
    super.key,
    this.size = 44,
    this.background = claySoft,
    this.foreground = clay,
    this.borderColor = clayBorder,
  });

  final String initial;
  final double size;
  final Color background;
  final Color foreground;
  final Color borderColor;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(size >= 48 ? Radii.lg : Radii.md),
      border: Border.all(color: borderColor, width: 1),
    ),
    alignment: Alignment.center,
    child: Text(
      initial,
      style: TextStyle(
        fontSize: size * 0.38,
        fontWeight: FontWeight.w700,
        color: foreground,
        height: 1.1,
      ),
    ),
  );
}

/// 扁平标签胶囊（支持可选前置图标，用于状态、分类、脱敏代号、评分等）
class FlatTag extends StatelessWidget {
  const FlatTag(
    this.label, {
    super.key,
    this.background = subtle,
    this.foreground = inkSecondary,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 12.5, color: foreground),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: foreground,
              height: 1.25,
            ),
          ),
        ),
      ],
    ),
  );
}

/// 根据业务状态返回扁平语义色标签
FlatTag statusTag(AppLocalizations s, Object? status) {
  final label = stateLabel(s, status);
  return switch (status) {
    'APPROVED' || 'REPLIED' => FlatTag(
      label,
      background: successSoft,
      foreground: successColor,
    ),
    'PENDING' ||
    'WAIT_FIRST' => FlatTag(label, background: goldSoft, foreground: goldColor),
    'REJECTED' || 'HAS_FOLLOWUP' => FlatTag(
      label,
      background: dangerSoft,
      foreground: dangerColor,
    ),
    _ => FlatTag(label),
  };
}

/// 标准空状态卡片
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Board(
    padding: const EdgeInsets.symmetric(
      horizontal: Space.lg,
      vertical: Space.xxl,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: paper,
            borderRadius: BorderRadius.circular(Radii.lg),
            border: Border.all(color: hairline, width: 1),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 22, color: inkMuted),
        ),
        const SizedBox(height: Space.sm),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: inkMuted),
        ),
      ],
    ),
  );
}

/// 标准错误重试卡片
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Board(
    borderColor: dangerBorder,
    color: dangerSoft,
    padding: const EdgeInsets.symmetric(
      horizontal: Space.md,
      vertical: Space.sm,
    ),
    child: Row(
      children: [
        const Icon(Icons.error_outline, size: 18, color: dangerColor),
        const SizedBox(width: Space.xs),
        Expanded(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: dangerColor),
          ),
        ),
        const SizedBox(width: Space.xs),
        TextButton(onPressed: onRetry, child: Text(retryLabel)),
      ],
    ),
  );
}

/// Android / iOS / PC 三端自适应居中滚动容器（支持可选下拉刷新与 SafeArea）
Widget contentList(
  List<Widget> children, {
  Future<void> Function()? onRefresh,
  double bottomClearance = 0,
}) => SafeArea(
  top: false,
  child: LayoutBuilder(
    builder: (context, constraints) {
      final horizontal = constraints.maxWidth < 360 ? Space.md : Space.xl;
      final vertical = isWideScreen(constraints.maxWidth)
          ? Space.xxl
          : Space.lg;
      final pad = EdgeInsets.fromLTRB(
        horizontal,
        vertical,
        horizontal,
        vertical + bottomClearance,
      );
      final list = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: pad,
        children: [
          for (final child in children)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: child,
            ),
          const SizedBox(height: Space.sm),
        ],
      );
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: onRefresh == null
              ? list
              : RefreshIndicator(
                  color: clay,
                  backgroundColor: surface,
                  onRefresh: onRefresh,
                  child: list,
                ),
        ),
      );
    },
  ),
);

Future<void> runAction(
  BuildContext context,
  Future<dynamic> Function() call,
) async {
  try {
    await call();
  } on ApiFailure catch (failure) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failureText(context.l10n, failure))),
      );
    }
  }
}

/// 主操作按钮与工具栏紧凑模式。
class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.compact = false,
    this.floating = false,
    this.loading = false,
    this.icon,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool compact;
  final bool floating;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 6),
        ] else if (icon != null) ...[
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 5),
        ],
        Flexible(child: child),
      ],
    );

    return TButton(
      onPressed: loading ? null : onPressed,
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(
          Size(
            0,
            floating
                ? 52
                : (compact ? kToolbarControlHeight : kPrimaryButtonHeight),
          ),
        ),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: floating ? 20 : (compact ? 12 : 16),
            vertical: compact ? 6 : 9,
          ),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return hairlineStrong;
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return clayHover;
          }
          return clay;
        }),
        foregroundColor: const WidgetStatePropertyAll(Colors.white),
        elevation: WidgetStatePropertyAll(floating ? 3 : 0),
        shadowColor: WidgetStatePropertyAll(
          floating ? ink.withValues(alpha: 0.26) : Colors.transparent,
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(floating ? 999 : Radii.md),
          ),
        ),
        textStyle: WidgetStatePropertyAll(
          TextStyle(
            fontSize: compact ? 13 : 14,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ),
      child: content,
    );
  }
}

/// 基于 TDesign `TSearchBar` 的紧凑扁平搜索框（严格 36px 总高度 + 10px 圆角 + 13px 字号）
class CompactSearchBar extends StatelessWidget {
  const CompactSearchBar({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onSubmitted,
    this.onClear,
  });

  final TextEditingController controller;
  final String hintText;
  final VoidCallback onSubmitted;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Container(
    height: kToolbarControlHeight,
    decoration: BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(Radii.md),
      border: Border.all(color: hairline, width: 1),
    ),
    clipBehavior: Clip.antiAlias,
    alignment: Alignment.center,
    child: TSearchBar(
      controller: controller,
      hintText: hintText,
      variant: TSearchBarVariant.square,
      clearable: true,
      onSubmitted: (_) => onSubmitted(),
      onClearPressed: onClear ?? onSubmitted,
    ),
  );
}

/// 统一 36px 工具栏按钮（用于「筛选」与「刷新」，与搜索框严格等高对齐、永不换行）
class ToolbarActionButton extends StatelessWidget {
  const ToolbarActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.highlighted = false,
    this.iconOnly = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool highlighted;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final foreground = highlighted ? clayHover : inkSecondary;
    final button = Material(
      color: highlighted ? claySoft : surface,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: BorderSide(color: highlighted ? clay : hairline, width: 1),
      ),
      child: InkWell(
        onTap: onPressed,
        splashColor: claySoft,
        child: SizedBox(
          height: kToolbarControlHeight,
          width: iconOnly ? kToolbarControlHeight : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 15, color: foreground),
                if (!iconOnly) ...[
                  const SizedBox(width: 4),
                  Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: foreground,
                      height: 1.2,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return iconOnly ? Tooltip(message: label, child: button) : button;
  }
}

/// 紧凑筛选触发按钮（36px 高度，激活态显示「筛选 · N」）
class FilterTriggerButton extends StatelessWidget {
  const FilterTriggerButton({
    super.key,
    required this.label,
    required this.activeCount,
    required this.expanded,
    required this.onPressed,
  });

  final String label;
  final int activeCount;
  final bool expanded;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ToolbarActionButton(
    icon: Icons.tune_rounded,
    label: activeCount > 0 ? '$label · $activeCount' : label,
    highlighted: expanded || activeCount > 0,
    onPressed: onPressed,
  );
}

/// 紧凑刷新按钮（严格 36px 高度，与搜索框、筛选按钮保持完全一致的视觉规范）
class InlineRefreshButton extends StatelessWidget {
  const InlineRefreshButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.iconOnly = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) => ToolbarActionButton(
    icon: Icons.refresh_rounded,
    label: label,
    onPressed: onPressed,
    iconOnly: iconOnly,
  );
}

/// 单行水平滚动状态胶囊栏（支持可选右侧固定控件，保证永不折行）
class StatusTabStrip extends StatelessWidget {
  const StatusTabStrip({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.trailing,
  });

  final List<(String, String)> options;
  final String selected;
  final ValueChanged<String> onSelected;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < options.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                _StatusPill(
                  label: options[i].$2,
                  selected: selected == options[i].$1,
                  onTap: () => onSelected(options[i].$1),
                ),
              ],
            ],
          ),
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: Space.xs), trailing!],
    ],
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? claySoft : Colors.transparent,
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    child: Semantics(
      selected: selected,
      child: InkWell(
        onTap: onTap,
        splashColor: claySoft,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.sm,
            vertical: 10,
          ),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? clayHover : inkSecondary,
              height: 1.2,
            ),
          ),
        ),
      ),
    ),
  );
}

/// 单个可点击移除的已选筛选条件
class ActiveFilterChip {
  const ActiveFilterChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;
}

/// 底部筛选弹窗分组定义
class FilterSheetGroup {
  const FilterSheetGroup({
    required this.key,
    required this.title,
    required this.options,
    required this.defaultValue,
  });

  final String key;
  final String title;
  final List<(String, String)> options;
  final String defaultValue;
}

/// 扁平移动端底部筛选弹窗（3列紧凑胶囊网格 + 草稿态选择 + 吸底重置/确认栏）
Future<Map<String, String>?> showFilterBottomSheet({
  required BuildContext context,
  required String title,
  required String resetLabel,
  required String confirmLabel,
  required List<FilterSheetGroup> groups,
  required Map<String, String> initialValues,
}) {
  final draft = Map<String, String>.from(initialValues);
  return showModalBottomSheet<Map<String, String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: surface,
    elevation: 0,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 640),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl)),
    ),
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) {
        final maxH = MediaQuery.sizeOf(context).height * 0.78;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxH),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: hairlineStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.md, 6, Space.xs, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ColoredBox(
                  color: creamSurface,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      Space.md,
                      Space.md,
                      Space.md,
                      Space.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < groups.length; i++) ...[
                          if (i > 0) const SizedBox(height: Space.md),
                          _FilterSheetRowGroup(
                            title: groups[i].title,
                            options: groups[i].options,
                            selected:
                                draft[groups[i].key] ?? groups[i].defaultValue,
                            onSelected: (value) => setSheetState(
                              () => draft[groups[i].key] = value,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: surface,
                  border: Border(top: BorderSide(color: hairline, width: 1)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.md,
                      Space.sm,
                      Space.md,
                      Space.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setSheetState(() {
                              for (final group in groups) {
                                draft[group.key] = group.defaultValue;
                              }
                            }),
                            child: Text(resetLabel),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ActionButton(
                            onPressed: () =>
                                Navigator.of(sheetContext)
                                    .pop(Map<String, String>.from(draft)),
                            child: Text(confirmLabel),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _FilterSheetRowGroup extends StatelessWidget {
  const _FilterSheetRowGroup({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final List<(String, String)> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 40,
        child: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xff8b8179),
              height: 1.25,
            ),
          ),
        ),
      ),
      const SizedBox(width: Space.xs),
      Expanded(
        child: Wrap(
          spacing: Space.xs,
          runSpacing: Space.xs,
          children: [
            for (final opt in options)
              _FilterStadiumPill(
                label: opt.$2,
                selected: selected == opt.$1,
                onTap: () => onSelected(opt.$1),
              ),
          ],
        ),
      ),
    ],
  );
}

class _FilterStadiumPill extends StatelessWidget {
  const _FilterStadiumPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? clay : surface,
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(999),
      side: BorderSide(color: selected ? clay : hairline, width: 1),
    ),
    child: InkWell(
      onTap: onTap,
      splashColor: claySoft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : const Color(0xff3a332e),
            height: 1.25,
          ),
        ),
      ),
    ),
  );
}

/// 列表的搜索、状态快捷筛选和已选条件。
class ListFilterToolbar extends StatelessWidget {
  const ListFilterToolbar({
    super.key,
    this.searchController,
    this.searchHint,
    this.onSearch,
    this.onRefresh,
    this.refreshLabel,
    this.filterLabel,
    this.activeFilters = const [],
    this.onOpenFilter,
    this.statusOptions = const [],
    this.selectedStatus = 'ALL',
    this.onSelectStatus,
    this.clearLabel = '',
    this.onClearFilters,
    this.footerNote,
  });

  final TextEditingController? searchController;
  final String? searchHint;
  final VoidCallback? onSearch;
  final VoidCallback? onRefresh;
  final String? refreshLabel;
  final String? filterLabel;
  final List<ActiveFilterChip> activeFilters;
  final VoidCallback? onOpenFilter;
  final List<(String, String)> statusOptions;
  final String selectedStatus;
  final ValueChanged<String>? onSelectStatus;
  final String clearLabel;
  final VoidCallback? onClearFilters;
  final String? footerNote;

  @override
  Widget build(BuildContext context) {
    final hasSearchRow = searchController != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasSearchRow)
          Row(
            children: [
              Expanded(
                child: CompactSearchBar(
                  controller: searchController!,
                  hintText: searchHint ?? '',
                  onSubmitted: onSearch ?? () {},
                  onClear: onSearch,
                ),
              ),
              if (onOpenFilter != null && filterLabel != null) ...[
                const SizedBox(width: 6),
                FilterTriggerButton(
                  label: filterLabel!,
                  activeCount: activeFilters.length,
                  expanded: false,
                  onPressed: onOpenFilter!,
                ),
              ],
              if (onRefresh != null && refreshLabel != null) ...[
                const SizedBox(width: 6),
                InlineRefreshButton(
                  label: refreshLabel!,
                  onPressed: onRefresh!,
                  iconOnly: MediaQuery.sizeOf(context).width <= 350,
                ),
              ],
            ],
          ),
        if (statusOptions.isNotEmpty && onSelectStatus != null) ...[
          if (hasSearchRow) const SizedBox(height: 10),
          StatusTabStrip(
            options: statusOptions,
            selected: selectedStatus,
            onSelected: onSelectStatus!,
            trailing: !hasSearchRow && onRefresh != null && refreshLabel != null
                ? InlineRefreshButton(
                    label: refreshLabel!,
                    onPressed: onRefresh!,
                  )
                : null,
          ),
        ],
        if (activeFilters.isNotEmpty && onClearFilters != null) ...[
          const SizedBox(height: 10),
          ActiveFilterStrip(
            chips: activeFilters,
            clearLabel: clearLabel,
            onClear: onClearFilters!,
          ),
        ],
        if (footerNote != null && footerNote!.isNotEmpty) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.info_outline_rounded, size: 14, color: inkMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  footerNote!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: inkMuted,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: Space.xs),
        const Divider(),
      ],
    );
  }
}

/// 已生效高级筛选可移除胶囊条（支持单条点击 × 移除 + 右侧一键清空）
class ActiveFilterStrip extends StatelessWidget {
  const ActiveFilterStrip({
    super.key,
    required this.chips,
    required this.clearLabel,
    required this.onClear,
  });

  final List<ActiveFilterChip> chips;
  final String clearLabel;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < chips.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Material(
                  color: claySoft,
                  elevation: 0,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Radii.sm),
                    side: const BorderSide(color: clayBorder, width: 1),
                  ),
                  child: InkWell(
                    onTap: chips[i].onRemove,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            chips[i].label,
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: clay,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.close_rounded,
                            size: 13,
                            color: clay,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      const SizedBox(width: Space.xs),
      GestureDetector(
        onTap: onClear,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Text(
            clearLabel,
            maxLines: 1,
            softWrap: false,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: clay,
            ),
          ),
        ),
      ),
    ],
  );
}
