# 悄悄说（HeartNote App）GitHub Actions 云端打包说明手册

> **适用仓库**：`heartnote-frontend-app-github`（https://github.com/hcly3015/heartnote-frontend-app-github）  
> **工作流文件**：`.github/workflows/build-mobile.yml`  
> **当前模式**：**无签名打包**（Android Debug 签名 Release APK + iOS `--no-codesign` 无签名 IPA）  
> **默认后端接口**：`https://heartnote-app.leruiyun.com/api/v1/app`

---

## 一、云端打包方案总览

由于阿里云云效默认构建集群仅提供 Linux 容器（不支持 macOS/Xcode），且 Android SDK + Flutter 依赖体量较大，本项目统一采用 **GitHub Actions 云端打包**，一次触发即可并行构建 **Android APK** 与 **iOS IPA**：

| 平台 | 运行环境 | 打包命令 | 产物名称 | Artifact 名称 | 当前签名状态 |
| --- | --- | --- | --- | --- | --- |
| **Android** | `ubuntu-latest` (JDK 21 + Flutter stable) | `flutter build apk --release --dart-define=HEARTNOTE_API=...` | `heartnote-android-unsigned.apk` | `heartnote-android-unsigned-apk` | 无正式签名（沿用 `build.gradle.kts` 默认 debug key，可直接安装测试） |
| **iOS** | `macos-latest` (Xcode + Flutter stable) | `flutter build ios --release --no-codesign --dart-define=HEARTNOTE_API=...` + 打包 `Payload/Runner.app` | `heartnote-ios-unsigned.ipa` | `heartnote-ios-unsigned-ipa` | 无签名（`--no-codesign`，可供企业重签工具 / AltStore / 后续正式签名升级使用） |

---

## 二、触发方式与产物下载

### 1. 自动触发
- 每次向 **`main`** 分支推送代码（仅修改 `.md` 文档时自动跳过，不浪费构建时长），GitHub Actions 会自动并行执行 `Build Android APK (Unsigned)` 和 `Build iOS IPA (Unsigned)`。

### 2. 手动触发（推荐发版或切换接口环境时使用）
1. 打开仓库 Actions 页面：https://github.com/hcly3015/heartnote-frontend-app-github/actions
2. 左侧选择 **`Build Android & iOS (Unsigned)`**。
3. 点击右侧 **`Run workflow`**，可按需填写参数：
   - **`api_base`**：后端 App API 地址，默认 `https://heartnote-app.leruiyun.com/api/v1/app`（如需打测试环境包可临时修改）。
   - **`build_android`**：是否打包 Android APK（默认勾选）。
   - **`build_ios`**：是否打包 iOS IPA（默认勾选）。
4. 点击绿色 **`Run workflow`** 按钮开始云端构建。

### 3. 下载打包产物（APK / IPA）
1. 进入对应一次运行记录（状态为绿色勾选 `Success`）。
2. 滚动到页面底部 **`Artifacts`** 区域：
   - 点击 **`heartnote-android-unsigned-apk`** 下载 ZIP，解压即得 `heartnote-android-unsigned.apk`。
   - 点击 **`heartnote-ios-unsigned-ipa`** 下载 ZIP，解压即得 `heartnote-ios-unsigned.ipa`。
3. 产物默认保留 **30 天**（可在 `build-mobile.yml` 的 `retention-days` 中调整）。

---

## 三、安装与测试说明（无签名阶段）

- **Android (`heartnote-android-unsigned.apk`)**：
  - 当前使用 Android 默认 debug 签名打包 Release 产物，**可直接拷贝到安卓真机或模拟器安装测试**（首次安装需允许「未知来源应用」）。
  - 注意：不能直接上架 Google Play / 国内应用商店，上架前需按第四节配置正式 Keystore 签名。
- **iOS (`heartnote-ios-unsigned.ipa`)**：
  - 由于未包含 Apple 开发者签名，无法直接通过 Xcode / TestFlight 安装到未越狱 iPhone。
  - 可用于：验证 iOS Release 编译通过、使用第三方重签工具（如 AltStore / Sideloadly / 爱思助手 / 企业签名平台）重签后安装测试，或等具备 Apple 开发者账号后按第四节升级为正式签名打包。

---

## 四、后续升级为「正式签名打包」的配置指南

等你准备好 Android Keystore 和 Apple 开发者证书后，只需在 GitHub 仓库的 **Settings → Secrets and variables → Actions → New repository secret** 中录入密钥，并按以下步骤升级工作流即可：

### 1. Android 正式签名升级步骤
1. 本地生成正式签名证书（妥善保存，切勿提交到 Git）：
   ```bash
   keytool -genkey -v -keystore heartnote-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias heartnote
   ```
2. 将 `.jks` 转为 Base64：
   ```powershell
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("heartnote-release.jks")) | Set-Clipboard
   ```
3. 在 GitHub Repository Secrets 中新增 4 个密钥：
   - `ANDROID_KEYSTORE_BASE64`：上述 Base64 字符串
   - `ANDROID_STORE_PASSWORD`：Keystore 密码
   - `ANDROID_KEY_PASSWORD`：Key 密码
   - `ANDROID_KEY_ALIAS`：`heartnote`
4. 修改 `android/app/build.gradle.kts` 读取 `android/key.properties` 作为 `signingConfigs.create("release")`，并在 `build-mobile.yml` 的构建步骤前由 Secrets 解码生成 `heartnote-release.jks` 与 `key.properties` 即可输出正式签名 APK / AAB（`flutter build appbundle --release`）。

### 2. iOS 正式签名升级步骤
1. 在 Apple Developer 后台准备：
   - 分发证书导出的 `.p12` 文件及导出密码
   - 对应 Bundle ID（`com.heartnote.heartnoteApp`）的 Provisioning Profile（`.mobileprovision`，Ad-Hoc 或 App Store）
2. 将 `.p12` 和 `.mobileprovision` 转为 Base64，在 GitHub Repository Secrets 中新增：
   - `IOS_CERTIFICATE_BASE64`、 `IOS_CERTIFICATE_PASSWORD`
   - `IOS_PROVISION_PROFILE_BASE64`
   - `IOS_KEYCHAIN_PASSWORD`（任意临时密码）
   - （可选）`APP_STORE_CONNECT_API_KEY`（用于自动上传 TestFlight）
3. 在 `build-mobile.yml` 的 `macos-latest` Job 中：
   - 创建临时 Keychain 导入 `.p12` 证书，并将 `.mobileprovision` 写入 `~/Library/MobileDevice/Provisioning Profiles/`；
   - 将 `flutter build ios --release --no-codesign` 替换为 `flutter build ipa --release --export-options-plist=ios/ExportOptions.plist --dart-define="HEARTNOTE_API=$API_BASE"`，产物位于 `build/ios/ipa/*.ipa`。

---

## 五、首次云端构建验证记录（双端验证通过）

- **验证运行链接**：https://github.com/hcly3015/heartnote-frontend-app-github/actions/runs/48501275819（Run #2，commit `11e8c15`）
- **验证状态**：**Android APK 与 iOS IPA 均已在云端编译成功并上传至 Artifacts**
  - **Android 产物**：`heartnote-android-unsigned-apk`（`24.2 MB`，`sha256:8afaa41d608cbd3b2b0bbee7908b64b1e817db39fb75f4d1409768ea9d555c9f`）
  - **iOS 产物**：`heartnote-ios-unsigned-ipa`（`7.38 MB`，`sha256:b4623c080b9aa4516b51966472daab465491aeaa6111083d0f0d54b1ff549405`，耗时 `4m 8s`）
- **关键排障记录**：项目 Android 工程使用 `Gradle 9.5.0` + `AGP 9.3.1`，需要 **JDK 21**；工作流已固定为 `java-version: "21"`，后续可直接复用。
