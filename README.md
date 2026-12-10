# 悄悄说 · Flutter 用户端与导师端 (`heartnote_app`)

同一套 Flutter +
TDesign 工程承载「悄悄说」**用户端**与**导师端**。导师入口需要后台授权和有效导师档案，通过有权限的账号登录后可在端内切换。

## 技术栈

- **框架与语言**：Flutter（已验证 3.50.1）、Dart SDK `^3.14.0`
- **UI 组件库**：`tdesign_flutter ^1.1.0`、Material Design
  (`uses-material-design: true`)
- **网络与存储**：`http ^1.6.0`、`shared_preferences ^2.5.6`
- **国际化**：`flutter_localizations`、`intl ^0.20.2`（配合 `l10n.yaml` 与
  `flutter: generate: true`）
- **代码规范与测试**：`flutter_lints ^6.0.0`、`flutter_test`

## 环境要求

- **Flutter / Dart**：Dart SDK `^3.14.0`（已验证 Flutter `3.50.1` + Dart
  `3.14`）。
- **Web 调试**：Chrome 浏览器。
- **Windows 客户端**：Visual Studio（需安装「使用 C++ 的桌面开发」工作负载）。
- **Android 客户端**：Android SDK、JDK 17+（`android/app/build.gradle.kts` 配置
  `JavaVersion.VERSION_17` / `JVM_17`，已验证 JDK 21）以及真机或模拟器。
- **iOS 客户端**：macOS、Xcode 及 CocoaPods（真机运行与打包需配置 Apple 开发者签名）。
- **前置服务**：本地联调需先启动 MySQL 与 Java App 服务，确认
  [健康检查](http://127.0.0.1:7083/actuator/health) 返回 `UP`（相关配置见
  [后端 README](../heartnote-master-cloud/README.md)）。

## 目录结构

```text
heartnote-frontend-app/
├── lib/
│   ├── l10n/                  # 国际化 ARB 资源文件（如 app_zh.arb）
│   ├── api.dart               # HeartNoteApi 网络封装与 HEARTNOTE_API 环境读取
│   ├── main.dart              # 应用入口
│   ├── relax.dart             # 放松/呼吸引导等模块
│   ├── strings.dart           # 文案与常量
│   ├── ui.dart                # 公共 UI 组件
│   └── wellness.dart          # 心情打卡、暖心签等模块
├── android/                   # Android 工程配置（applicationId: com.heartnote.heartnote_app）
├── ios/                       # iOS 工程配置
├── web/                       # Web 入口与静态资源
├── windows/                   # Windows 桌面端工程配置
├── test/                      # 单元测试与 Widget 测试
├── l10n.yaml                  # 国际化代码生成配置
├── web_dev_config.yaml        # Web 开发服务器代理配置（6553 -> 7083）
├── pubspec.yaml               # 依赖与资源配置
└── APP-TEST-CREDENTIALS.md    # 本机联调测试账号说明
```

## 依赖安装与代码生成

在 `heartnote-frontend-app` 目录下执行：

```powershell
flutter pub get
```

如修改了 `lib/l10n/*.arb` 文案资源，需重新生成本地化代码：

```powershell
flutter gen-l10n
```

## 环境配置与 `--dart-define`

本项目当前未配置多套 Android/iOS `flavor`，环境地址通过编译期参数
`--dart-define=HEARTNOTE_API=<URL>` 控制（见 `lib/api.dart`）：

| 运行平台                 | 未传 `HEARTNOTE_API` 时的默认地址  | 说明                                                                                             |
| ------------------------ | ---------------------------------- | ------------------------------------------------------------------------------------------------ |
| **Web**                  | 页面同源 `/api/v1/app`             | 本地开发时 `web_dev_config.yaml` 将 `127.0.0.1:6553/api/v1/app/` 代理到 `http://127.0.0.1:7083/` |
| **Android 模拟器**       | `http://10.0.2.2:7083/api/v1/app`  | 通过宿主机回环映射访问本地后端                                                                   |
| **Windows / iOS 模拟器** | `http://127.0.0.1:7083/api/v1/app` | 直接访问本机后端                                                                                 |

显式指定后端地址示例：

```powershell
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=6553 --dart-define=HEARTNOTE_API=http://127.0.0.1:7083/api/v1/app
```

> 部署 Web 时，建议为站点的 `/api/v1/app` 配置同源反向代理到 Java
> App 服务；若通过 `--dart-define=HEARTNOTE_API=...`
> 跨域直连其他来源，请在启动 Java App 服务前设置 `HEARTNOTE_APP_WEB_ORIGINS`
> 允许对应页面来源。真机调试请传入设备可访问的局域网/公网 API 地址。

## 本地运行与检查

### 1. Web 调试（推荐）

在 `heartnote-frontend-app` 根目录运行：

```powershell
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=6553
```

等待编译完成后，在 Chrome 中访问
[http://127.0.0.1:6553](http://127.0.0.1:6553)。结束前台调试按
`Ctrl+C`。四个联调测试账号见
[APP-TEST-CREDENTIALS.md](./APP-TEST-CREDENTIALS.md)。

### 2. 原生端运行与代码检查

```powershell
# 查看可用设备
flutter devices

# Windows 桌面端
flutter run -d windows

# Android 设备/模拟器
flutter run -d <Android设备ID>

# iOS 设备/模拟器（需 macOS）
flutter run -d <iOS设备ID>

# 静态分析与测试
flutter analyze
flutter test
```

## 打包发布命令

生产环境建议通过 `--dart-define=HEARTNOTE_API=https://<your-domain>/api/v1/app`
指定正式 HTTPS 接口地址。

```powershell
# Android APK
flutter build apk --release --dart-define=HEARTNOTE_API=https://<your-domain>/api/v1/app

# Android App Bundle (AAB)
flutter build appbundle --release --dart-define=HEARTNOTE_API=https://<your-domain>/api/v1/app

# iOS（需 macOS + Xcode，已配置签名）
flutter build ios --release --dart-define=HEARTNOTE_API=https://<your-domain>/api/v1/app

# Web
flutter build web --release --dart-define=HEARTNOTE_API=/api/v1/app

# Windows
flutter build windows --release --dart-define=HEARTNOTE_API=https://<your-domain>/api/v1/app
```

> 注意：`android/app/build.gradle.kts` 当前 `buildTypes.release` 默认使用
> `debug` 签名配置，正式上架前请替换为自己的 `release` 签名配置。

## 界面语言

登录页及登录后的顶部栏均提供语言菜单，支持**简体中文**和
**English**，选择会保存在当前客户端（`shared_preferences`）。文案资源位于
`lib/l10n/*.arb`，修改后执行
`flutter gen-l10n`。后端配置文案当前用于简体中文界面，用户倾诉、导师回信、签文正文保留原文。

## 常见问题

### Windows 下释放 6553 端口

启动时报 `Failed to bind web development server` 或
`errno = 10048`，表示 6553 端口已被占用。如果现有服务就是悄悄说 Web，直接访问
[http://127.0.0.1:6553](http://127.0.0.1:6553)
即可；如需重启，优先在原 Flutter 终端按 `Ctrl+C` 结束旧实例。

若找不到原终端，可在 PowerShell 查询并结束监听 6553 的进程：

```powershell
$listeners = Get-NetTCPConnection -LocalPort 6553 -State Listen -ErrorAction SilentlyContinue
$listeners | Select-Object LocalAddress, LocalPort, OwningProcess
$listeners.OwningProcess | Sort-Object -Unique | ForEach-Object {
  Get-CimInstance Win32_Process -Filter "ProcessId = $_" |
    Select-Object ProcessId, Name, CommandLine
}
```

确认 `CommandLine` 对应旧的 Flutter Web 服务后，按 PID 结束进程并重新启动：

```powershell
$servicePid = [int](Read-Host '输入已确认的 Flutter Web 进程 PID')
$currentOwners = (Get-NetTCPConnection -LocalPort 6553 -State Listen -ErrorAction SilentlyContinue).OwningProcess
if ($servicePid -in $currentOwners) {
  Stop-Process -Id $servicePid
}
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=6553
```

## 原型 v1.8 核对

| 范围   | 当前覆盖                                                                                                                         | 待补齐                                                                                                         |
| ------ | -------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| 用户端 | 密码登录、写悄悄话与仅自己封存、回信详情、补充倾诉、结贴、星评、导师列表、心情打卡、时光慢递、呼吸引导、碎纸机、暖心签、站内消息 | 短信登录、注册、找回密码、启动隐私锁、图片上传和预览、导师详情与包月订阅、定向发布、慢递拆阅标记和部分动态文案 |
| 导师端 | 授权切换、脱敏话题池、写回信、审核结果与重提、接单与休息状态                                                                     | 接单锁定、话题池和回信记录的原型筛选、详情统计、语音回信                                                       |

原型外壳、预览切换和模拟时间属于演示控件。正式入口使用账号和角色权限。
