# Overrun · 健身课程预约 Flutter App

Overrun 是一个 Android 优先的健身课程预约演示。用户可以浏览工作室和课程、选择教练与时段、查看预约日程，并体验消息、评价和账户管理。

界面根据 Pixso「OVERRUN - FITNESS UI KIT」的 43 个移动端画板实现。设计文件还包含独立的桌面网页分类和设计规范。App 使用规范中的标志、配色、Righteous 描边标题与 DM Sans 正文。页面中的照片、引导插图和地图素材由 Pixso MCP 导出。

## 主要界面

以下图片来自 Flutter App 在 Android 模拟器上的实际运行。页面编号、Pixso 画板与完整截图见 [界面截图索引](docs/SCREENS.md)。

| 首页 | 探索分类 | 课程详情 |
| --- | --- | --- |
| <img src="docs/screenshots/13.png" width="230" alt="首页与即将开始的课程"> | <img src="docs/screenshots/22.png" width="230" alt="探索运动类别"> | <img src="docs/screenshots/25.png" width="230" alt="私教瑜伽课程详情"> |

| 选择预约时段 | 我的日程 | 我的账户 |
| --- | --- | --- |
| <img src="docs/screenshots/20.png" width="230" alt="按早中晚选择预约时段"> | <img src="docs/screenshots/28.png" width="230" alt="日程月历与课程卡片"> | <img src="docs/screenshots/37.png" width="230" alt="账户信息与常用入口"> |

## 功能范围

| 模块 | 可体验的操作 |
| --- | --- |
| 引导与登录 | 滑动引导、登录和注册输入校验、演示验证码、选择兴趣与目标 |
| 课程预约 | 浏览工作室和示意地图，选择服务、教练、日期与时段 |
| 探索 | 浏览运动类别、设置探索偏好、搜索课程、查看详情与收藏 |
| 我的日程 | 切换月历和列表、查看预约日期、打开课程详情与消息 |
| 通知与博客 | 从通知进入预约与评价，发送本地消息，阅读文章 |
| 我的账户 | 编辑个人资料、查看收藏、添加演示卡片、调整设置、退出登录 |

预约、收藏、消息、评价和账户编辑保存在当前会话内，重启后恢复示例数据。日程沿用设计稿中的 2020 年示例，验证码、地图、扫卡和支付也使用演示数据。登录只校验输入格式，完整卡号和密码只存在于相应输入表单中。

## 项目结构与架构

```text
OverrunBookingTrainer/
├─ lib/
│  ├─ main.dart                       # Flutter 启动入口
│  ├─ app.dart                        # App 主题、导航和画板路由
│  ├─ core/
│  │  ├─ session.dart                 # 画板枚举、示例数据与会话状态
│  │  └─ ui.dart                      # 共用标题、卡片、表单、页壳和底部导航
│  └─ features/
│     ├─ onboarding.dart             # 引导、登录、注册和兴趣偏好
│     ├─ discovery.dart              # 首页、工作室、探索和课程详情
│     ├─ booking.dart                # 教练、日期、时段、确认和日程
│     ├─ social.dart                 # 通知、消息、评价与文章
│     └─ account.dart                # 资料、支付方式与设置
├─ assets/
│  ├─ images/                         # Pixso 图层导出的 WebP 素材
│  └─ fonts/                          # Righteous、DM Sans 及字体许可证
├─ android/                           # Android 构建和启动图标
├─ test/                              # 画板布局和登录校验
├─ integration_test/                  # 模拟器截图和预约流程测试
├─ test_driver/                       # 把 Android 截图写回项目
├─ tool/capture.ps1                   # 复用已连接的 Android 设备
└─ docs/
   ├─ SCREENS.md                       # 43 个画板与截图对应表
   └─ screenshots/                    # Flutter 实际渲染的 PNG
```

`OverrunApp` 用 Flutter 的 `Navigator` 将画板映射到各功能模块。`SessionScope` 通过 `InheritedNotifier` 向页面共享 `Session`，日期、时段、收藏和消息在各模块之间保持一致。表单输入和页面滚动由对应控件管理。项目的 App 运行时依赖只有 Flutter SDK。

## 本地运行

```powershell
flutter pub get
flutter devices
flutter run -d 127.0.0.1:5555 --no-enable-impeller
```

引导页可点击 **Skip** 进入登录。演示手机号可使用 `09012345678`，密码使用至少 6 位字符。注册流程的演示验证码是 `1170`。测试支付卡片时可切换到 **Scan card** 并保存样例卡。

## 验证与截图复现

```powershell
flutter analyze
flutter test --concurrency=1
pwsh -ExecutionPolicy Bypass -File tool/capture.ps1
```

截图脚本使用 Flutter 3.47.7、Dart 3.13.5 和已连接的 Android 11 x86_64 模拟器，以 375 × 812 逻辑尺寸批量打开画板。脚本完成或出错时会恢复设备原有的分辨率和密度设置。可用 `-Device` 指定另一台已连接设备。

本机的 Android 构建已用 Gradle 8.14、AGP 8.13.0 和 Kotlin 2.2.20 验证。
