# 今天吃什么 · today-eat-app

校园食堂随机点菜 App（课程原型）。包含一份可直接打开的高保真 HTML 原型，以及一套可编译运行到真机的 Flutter 实现。设计严格对齐 Flutter 官方默认的 Material 3 规范，不添加自定义配色与字号。

## 功能

| 页面 | 内容 |
|---|---|
| 首页 | 搜索框、食堂列表（4 个）、菜品列表（4 个）、右下角「随机抽签」FAB、右上角头像入口 |
| 详情页 | 头图、名称与元信息、简介、窗口信息、今日供应菜品、底部「收藏 / 再抽一次」操作栏 |
| 个人中心 | 用户信息、已收藏 / 抽签次数 / 本地占用三项统计、设置列表（含开关）、清除本地数据 |

交互流程：

- 点击任意卡片 → 进入对应详情页（标题、图片、信息随条目变化）
- 点击「随机抽签」→ 从 4 个食堂 + 4 个菜品中随机抽取，写入历史；根据「抽签后自动进入详情」开关决定跳转还是仅提示
- 详情页「再抽一次」→ 随机换一项并替换当前页面
- 收藏状态、抽签历史、开关设置全部持久化到本机，退出重进仍保留

## 目录结构

```
.
├── prototype.html          # 单文件原型（375×812，双击即可运行）
├── 组件参数说明.md          # Material 3 组件参数、页面布局与 Flutter 对照
└── today_eat_app/          # Flutter 工程
    ├── lib/
    │   ├── main.dart               # 入口，ThemeData(useMaterial3: true)
    │   ├── models/food_item.dart   # 数据模型（带唯一 id）
    │   ├── data/demo_data.dart     # 演示数据：食堂 / 菜品 / 抽签池
    │   ├── services/local_store.dart # 本地存储封装
    │   └── pages/                  # home_page / detail_page / profile_page
    ├── assets/images/              # 7 张本地图片
    └── android / ios / web         # 平台工程
```

## 本地存储

基于 [`shared_preferences`](https://pub.dev/packages/shared_preferences)，全部读写集中在 `lib/services/local_store.dart`，页面只调用该封装。

| 键 | 类型 | 说明 |
|---|---|---|
| `favorites` | `List<String>` | 已收藏条目的 `FoodItem.id` |
| `draw_history` | `List<String>` | 抽签结果名称，最新在前，最多保留 50 条 |
| `auto_open_detail` | `bool` | 抽签后是否自动进入详情，默认 `true` |

对应平台落盘位置：Android `SharedPreferences` XML、iOS `NSUserDefaults`、Web 浏览器 `localStorage`。数据不上传服务器。

## 运行

Flutter 需要 3.x（Dart SDK `^3.13.5`）。

```bash
cd today_eat_app
flutter pub get
flutter run              # 连接真机或模拟器
flutter run -d chrome    # 浏览器预览
```

构建 Web 版本：

```bash
flutter build web --release
python -m http.server 8090 --directory build/web
```

只看设计原型：直接用浏览器打开根目录的 `prototype.html`（图片已内嵌为 Base64，离线可用）。

## 设计规范

- 画布固定 375 × 812，全部使用固定像素，无响应式缩放
- 主题取 Flutter 默认 `ThemeData(useMaterial3: true)`，主色 `#6750A4`，页面底色 `#FEF7FF`
- AppBar 高 64、Card 圆角 12 / elevation 1 / margin 4、按钮高 40、FAB 高 56
- 文字使用 `textTheme` 角色（`titleMedium`、`bodySmall`、`labelMedium` 等），不覆盖默认字号

详细参数见 [组件参数说明.md](组件参数说明.md)。

## 说明

- 仅使用基础组件、布局组件与可滚动组件（`Scaffold`、`ListView`、`Column`、`Row`、`Card`、`InkWell`、`Switch` 等），未使用状态管理框架与后端接口
- 演示数据为静态常量，窗口信息与供应菜品为同一份示例内容
- 收藏与抽签历史目前只展示数量，未提供独立列表页
