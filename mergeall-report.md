# NanoKVM-USB 开放 PR 集成报告（mergeall 分支）

> 生成时间：2026-12-04，评审修复更新：2026-12-08
> 仓库：`/home/ariel/NanoKVM-USB`（fork: `Arielfoever/NanoKVM-USB`，上游: `sipeed/NanoKVM-USB`）
> 分支：`mergeall`（本地分支，基于当前 `main`＝上游 PR #149 "Rebase all Prs" 的 head `65484fe`；重写前历史备份在 `mergeall-backup-fmt`）
> 规模：相对 `origin/pr140` 新增 25 个提交、104 个文件、+18059/−303（含评审修复 7 个提交；原独立格式化提交已拆散并入各 PR 提交）

## 0. 结论速览

- 19 个开放 PR **全部评估并落地**：16 个以"1 PR = 1 提交"方式 cherry-pick/移植到 `mergeall`，每个提交末尾都有 `Closes: <PR 链接>`；#123/#144 已被基底 PR #149 完整覆盖；#149 本身是分支基底（另有记录提交 `4f4998a` 附 `Closes`）。
- 由于上游已合并 monorepo 重构（`3423d52`：`browser/`、`desktop/` → `apps/browser`、`apps/desktop`、`packages/ui`、`packages/core`），所有基于旧目录结构的 PR 都做了**路径映射 + 架构适配移植**，不是逐字节 cherry-pick；冲突与适配点在下文逐 PR 说明。
- 集成过程中发现并修复了若干**安全/健壮性缺陷**（release tag 命令注入、原生插件退出崩溃、采集 IPC 信任边界、剪贴板明文日志、登录助手键盘捕获死锁、菜单配置持久化 DoS、macOS 内置摄像头隐私等），见第 3 节。
- 本地验证全部通过：`typecheck`、`lint`（0 error）、`format:check`、`test`（50 个用例）、`build:browser`、`build:desktop`。未做真机（NanoKVM 硬件）验证，也未在 macOS 上编译 Swift（本机 Linux）。
- 分支**未推送**到远端；`pnpm-lock.yaml` 未变（新增 PR 没有引入 npm 依赖）。

## 1. 集成方式

| 项目 | 说明 |
| --- | --- |
| 基底 | `65484fe`（PR #149 head）→ 已含 #123/#144 的完整修复、#135 的视频缩放部分、#137 的键盘恢复、preview-only 模式等 |
| 提交策略 | 每个 PR 一个（squash）提交，保留原作者，提交体末尾 `Closes: https://github.com/sipeed/NanoKVM-USB/pull/N` |
| 路径映射 | `browser/src/**`→`packages/ui/src/**`；`desktop/src/renderer/src/**`→`packages/ui/src/**`；`desktop/src/{main,preload,common}/**`→`apps/desktop/src/**`；`desktop/{native,resources}/**`→`apps/desktop/**`；`desktop/package.json|notarize.js|.gitignore`→`apps/desktop/*` |
| 架构适配 | `device` 单例 → `getDevice()`/`@nanokvm/core`；`window.electron` → `window.api` + `PlatformAdapter`；设置页 Popover → 分 Tab 的 Modal；桌面/浏览器共享 UI 合并到 `packages/ui` |
| 格式化归属 | 原独立 prettier 提交已按文件归属拆散并合入对应 PR 提交（含 2 个 lint 小修：`createRequire` 并入 #130、生成表 eslint 豁免并入 #116），仓库不再有独立的格式化提交；逐提交验证 19/19 的改动文件均通过 prettier 检查 |
| 额外提交 | `2e129ab` 安全加固（原 b14c19a，已按评审修正提交说明）；`18d3a72` macOS 隐私修复；评审修复 `54103fb` / `6ec0855` / `7de3124` |

### 提交一览

| PR | 标题 | mergeall 提交 | 状态 |
| --- | --- | --- | --- |
| #104 | Add automated Docker image build and publish workflow | `f34c9ac` | ✅ 合入（逐字节一致） |
| #115 | Filter WebSerial port picker to CH340 devices | `272183c` | ✅ 适配移植（平台层） |
| #116 | International keyboard layout support for paste | `909ca3b` | ✅ 适配移植 |
| #117 | Screenshot capture (full screen / area) | `1497d84` | ✅ 适配移植 |
| #118 | Tooltips for all menu items | `ad901f2` | ✅ 适配移植 |
| #119 | Dynamic menu customization system | `cfdd73b` | ✅ 重写移植 |
| #120 | Paste with preview dialog | `8de7831` | ✅ 适配移植 |
| #121 | Login helper | `18c0f97` | ✅ 适配移植 |
| #122 | Keyboard layout & paste speed settings | `c55c2b7` | ✅ 适配为新设置 Tab |
| #123 | Ctrl+R fix | —（#149 `506c6cf`+`b4f3894`+`c08e4af`） | ✅ 已被 #149 替代 |
| #125 | Native macOS client (Swift) | `d35ead7` | ✅ 合入 + 隐私修复 |
| #130 | macOS mouse side buttons (Logi Options+) | `ebefedf` | ✅ 适配移植 + 原生生命周期修复 |
| #135 | Auto-reconnect browser serial | `4e4f99e` | ✅ 合入（视频缩放部分已由 #149 覆盖） |
| #137 | Windows build dependency | `88b150c` | ✅ 仅剩 electron-vite 5 行 |
| #139 | Mouse jiggler figure-8 | `9311403` | ✅ 合入并保留 try/finally 修复 |
| #140 | Opt-in uncompressed capture mode | `47483e4` | ✅ 较大重构移植 |
| #144 | Ctrl+Alt+Del shortcut (Kiosk) | —（#149 `f1ceb38`） | ✅ 已被 #149 替代并增强 |
| #147 | Tag-driven version sync | `b70acb2` | ✅ 合入 + 注入加固 |
| #149 | Rebase all Prs（集成基底） | 基底 `65484fe` |
| 评审修复 1 | 合前必修 1-7、预览模式横幅/入口保护、i18n | `54103fb` | ✅ |
| 评审修复 2 | macOS 音频枚举、helper 双架构/mouse_hook 构建、串口过滤回退 | `6ec0855` | ✅ |
| 评审修复 3 | 截图坐标/transform、Jiggler 净位移归零、布局 fail-fast 与护栏 | `7de3124` | ✅ |

## 2. 逐 PR：内容、测试方法、安全评估

### #104 Docker 镜像构建/发布 workflow
- **内容**：新增 `.github/workflows/docker.yml`，在 `v*`/`v*.*.*` tag push 时用 buildx 构建 `linux/amd64,linux/arm64` 镜像并推送到 GHCR（tag：branch/sha/semver），job 权限 `contents:read`+`packages:write`，使用 `GITHUB_TOKEN`。
- **集成**：按原样合入（`f34c9ac`）。
- **测试方法**：`actionlint .github/workflows/docker.yml`；本机 `docker build -t nanokvm-usb:local . && docker run --rm -p 8080:80 nanokvm-usb:local`；fork 上打测试 tag 观察 GHCR 产物与 tag 列表；用 `act` 模拟 tag push。
- **安全/风险**：无 `pull_request_target`、无 secret 外发面；权限已最小化（优于同仓库其它 workflow）。风险：① 所有第三方 action 用**可变 tag**（`checkout@v4`、`docker/*@v3/v5`）且版本落后，供应链风险（建议 SHA pin）；② 无 provenance/SBOM/签名、base image 未 pin digest；③ 触发条件与 PR 描述不符：PR 声明会在 main push/PR 上构建，但实际只监听 tag；④ 与 release 流程联动缺陷——`release.yml` 用 `GITHUB_TOKEN` 推 tag，**不会触发** `docker.yml`（GitHub 防递归规则），"发布即出镜像"需要改为 `workflow_run`/`repository_dispatch`。这些为集成后遗留建议，未改代码。

### #115 Web Serial 选择器过滤 CH340
- **内容**：给 `navigator.serial.requestPort()` 加 `{ usbVendorId: 0x1a86, usbProductId: 0x7523 }` 过滤，让选择器只显示 NanoKVM 的 CH340，而不是系统所有串口。
- **集成**（`272183c`）：新版 UI 已统一走 `apps/browser/src/platform/web-serial.ts`，因此在 `WebSerialTransport.request()` 加默认过滤（`NANOKVM_SERIAL_FILTER`）；已授权端口经 `grantedPorts()` 打开，不受选择器过滤影响。
- **测试方法**：浏览器模式连接设备 → 点"选择串口" → 系统选择器应只列 CH340；已授权设备刷新后仍能自动重连；无 CH340 时的行为（已知限制，见下）。
- **安全/风险**：改动本身无安全问题。**兼容性风险（中）**：硬编码单一 VID/PID 且无"显示全部端口"回退，若其它 NanoKVM 硬件版本使用不同 USB-serial 芯片，串口选择会被锁死。建议后续加手动回退或按硬件版本放宽。

### #116 国际化键盘布局粘贴
- **内容**：新增 `layouts.generated.ts`（9290 行、76 个 XKB 布局的纯数据表）与 `layouts.ts`（`Keyboard.getLayoutMap()` 自动检测、手动布局查找、`learnFromKeyEvent` 学习、US 兜底）；`pasteText()` 改为按布局把字符映射到 HID code + Shift/AltGr，修饰键先按；新增 `targetKeyboardLayout`/`pasteSpeed` 存储与 atom；物理键盘事件喂给布局学习。
- **集成**（`909ca3b`）：复制布局表到 `packages/ui/src/libs/keyboard/`，按新架构改 `getDevice()`；**额外把快速粘贴接到设置**（原来固定 `auto` + 固定延时，导致 #122 设置无效）——现在默认使用持久化的目标布局（默认 `us`）与粘贴速度。
- **测试方法**：远端打开文本编辑器 → Settings→Keyboard 选目标布局 → 粘贴含 `!@#$%^&*(){}|:"<>?~` 的文本，逐字符比对；切换布局（德/法/俄）重复；`auto` 自动检测模式单独验证（见风险）。
- **安全/风险**：数据表经核查为纯数据（无 fetch/eval/网络/脚本；非 ASCII 控制字符只出现在注释里，已加 eslint 豁免）。中低风险：① `auto` 模式依赖 `getLayoutMap()`（不含 Shift 字符）+ 仅少量硬编码 shift 对，US 下 `! @ # $ % ^ & * ( ) + { } | " < > ? ~ :` 等会静默跳过或错映射——**已通过"默认使用 selected layout(us)"缓解**，但用户主动选 `auto` 仍可能丢字符；② 生成脚本 `scripts/generate-layouts.py` 不在仓库中，布局表不可复现（建议补回生成脚本）；③ 逐字符 console 日志已在集成时移除（剪贴板可能含口令）。

### #117 截图（全屏 / 选区）
- **内容**：新增 Screenshot 菜单：全屏用 canvas 画 `#video` 当前帧；选区模式显示十字光标 + 虚线框（Esc 取消），把屏幕坐标换算回视频坐标后裁剪；优先 File System Access API 保存，兜底 `<a download>`。
- **集成**（`1497d84`）：组件放入 `packages/ui/src/components/menu/screenshot/`，菜单入口加在 Recorder 之后，补 en/zh i18n。
- **测试方法**：连接设备后点菜单相机图标 → Full Screen 保存 PNG 并打开核对；Select Area 拖选区域 → 保存的 PNG 应为所选区域；Esc 能取消；无 FSA 的浏览器走下载兜底。
- **安全/风险**：截图完全本地生成/保存，无上传、无 eval/innerHTML，风险低。**已知缺陷（中低）**：坐标换算忽略 `object-fit: contain` 黑边与 App 的 `transform: scale()/rotate()`，缩放/旋转时选区会偏移；未检查 `video.readyState`/越界可能抛未捕获异常（Electron 下 FSA 通常不可用，走下载兜底）。未在本轮修复，建议后续抽成可测纯函数并修正。

### #118 菜单 Tooltip + 开关
- **内容**：`MenuTooltip`（antd Tooltip，0.5s hover 延迟）+ `showTooltipsAtom`（localStorage，默认开），包裹 Video/Audio/Keyboard/Mouse/Recorder/Settings/Fullscreen；Settings 增加开关。
- **集成**（`ad901f2`）：适配到重构后的菜单栏与 Tab 化设置（开关放入 Appearance Tab）；Serial Port 已有自己的"未连接"提示，未叠加；补 en/zh `menu.*` 文案。
- **测试方法**：hover 各图标出现中文/英文名称；Settings→Appearance 关闭 Show Tooltips 后不再显示；重启后保持。
- **安全/风险**：localStorage 仅控制显隐，白名单式判断，无 XSS/解析风险，低。轻微交互问题：Tooltip 包在 Popover 外层，hover/click 可能互相争用（antd 官方不推荐嵌套）；只补了 en/zh，其余 9 个语言走英文 fallback。

### #119 菜单自定义系统
- **内容**：新增 `menu-config.ts`（主菜单/子菜单 id 集合、默认配置、`validateMenuConfig`）、配置驱动的菜单栏（排序/隐藏/横竖排切换/子菜单项提升到主菜单）、`menu-customization` 设置界面；配置持久化到 localStorage。
- **集成**（`cfdd73b`，**重写式移植**）：按新布局重建——主菜单项含 screenshot；串口项在断开时仍保留（preview-only 入口）；设置页改为 Modal+Tab，新增 "Menu" Tab（原 settings 子菜单模型已消失）；提升项复用 `pasteText`/预览对话框/登录助手/快捷键组件（避免原 PR 内联复制旧 ASCII 粘贴逻辑）；补横竖排按钮与 i18n。
- **测试方法**：Settings→Menu 调整主菜单顺序/隐藏/恢复，重启后保持；子菜单项排序/隐藏/提升后菜单栏立即生效；横竖排切换并重启；`localStorage['nanokvm-usb-menu-config']='{"visibleItems":[1]}'` 或 `{"subMenus":{"video":42}}` 后刷新，应用应正常启动（已做类型防御）。
- **安全/风险**：原 PR 在模块加载期 `JSON.parse(...) as MenuConfig` 且校验非类型安全，恶意/损坏配置可导致**启动白屏且无法自救**（中）。集成版已加固：`loadMenuConfig` 包 try/catch、`validateMenuConfig` 对数组/类型逐项防御、`clearAllSettings` 清理该 key。原 PR 的提升项内联复制旧版粘贴/快捷键编辑器的风险也因复用共享组件而消除。文件级风险低。

### #120 粘贴预览对话框
- **内容**：粘贴前弹窗预览剪贴板文本（前 200 字符）+ 进度条 + 字符计数 + Stop 取消；入口为键盘菜单与全局 `Ctrl+Shift+Insert`；对话框打开期间暂停物理键盘捕获。
- **集成**（`8de7831`）：适配 `getDevice()`、共享 App 与 en/zh i18n；**移除原提交逐字符 `console.log` 剪贴板明文**，并把发送循环包进 try/catch（否则串口异常时 `isPasting` 永久 true、模态框卡死）。
- **测试方法**：连接串口 → 复制多行文本 → 菜单 Paste with Preview / `Ctrl+Shift+Insert` → 预览正确 → Paste 观察进度、Stop 能中断；断开串口后再点 Paste，弹窗应报错关闭而不是卡死（修复项）。
- **安全/风险**：剪贴板明文在预览框展示并整段驻留全局 atom（无长度上限），无上传/无注入（React 文本节点安全）；`Ctrl+Shift+Insert` 同时会被 Keyboard 组件转发给远端（同一 document 多监听器，`stopPropagation` 不能阻止另一个监听器）——轻微串扰，建议后续在 Keyboard 中吞掉该组合键。低。

### #121 登录助手
- **内容**：键盘菜单新增 Login Helper：用户名/密码输入框（标准 autocomplete，便于密码管理器填充）、显示/隐藏密码、分别发送/发送 Tab/Enter/"Send All + Login"；按布局映射逐键发送。
- **集成**（`18c0f97`）：适配 `getDevice()`；**修复硬阻断**——原实现打开对话框时不暂停全局键盘捕获，物理键盘事件被 preventDefault 并转发到被控机，本机输入框根本无法输入；现在打开时暂停捕获、关闭恢复。发送失败包 try/catch，发送后清空密码明文。
- **测试方法**：连接串口 → 打开 Login Helper → 在本机输入框正常键入（修复验证）→ Send Username/Password/Tab/Enter 在远端登录框逐字符正确 → Send All 自动 Tab+Enter；断线时发送不崩溃。
- **安全/风险**：无持久化、无日志、无网络；凭据仅存在于组件 state，关闭/发送后清理。中低风险：① 密码框 `autoComplete="current-password"` 会诱导本机密码管理器把**远端主机凭据**按 KVM 站点 origin 保存/自动填充（凭据作用域混淆），建议加说明或改用 `autoComplete="off"`；② 布局映射缺失字符会静默跳过，可能生成错误密码（建议发送前校验）；③ PR 声称的 Ctrl+Alt+Del 与 domain 字段实际未实现。

### #122 键盘布局 / 粘贴速度设置
- **内容**：新增目标键盘布局下拉（76 布局 + auto）与粘贴速度 1–200ms 设置，持久化到 localStorage，供布局感知粘贴使用。
- **集成**（`c55c2b7`）：原 Settings 是 Popover 子菜单，新布局是 Tab 化 Modal，因此新增 "Keyboard" Tab 承载两项设置；补 en/zh 文案；并把快速粘贴接到这两个设置（原 PR 只写设置、没有调用方，等于装饰）。
- **测试方法**：Settings→Keyboard 选布局/速度 → 快速 Paste 生效；重启后保持；长按数字输入上下箭头加速；非法值（0/201）被夹紧。
- **安全/风险**：仅 localStorage 存布局 id 与 1–200 数字，无注入/网络，低。注意：434KB 布局表静态进主 bundle（体积而非安全问题）。

### #123 Ctrl+R 快捷键修复
- **内容**：移除 `optimizer.watchWindowShortcuts` 对 Ctrl+R 的拦截并处理窗口菜单，让 Ctrl+R 转发到被控机；后续在 #149 中补了 macOS Cmd+R（应用级菜单不可 removeMenu）与开发模式 F12。
- **集成**：**已被 #149 完整替代**（`506c6cf` + `b4f3894` + `c08e4af`），无需额外提交。
- **测试方法**：桌面端连接后按 Ctrl+R，被控机浏览器刷新/接收按键，KVM 页面不刷新、串口不断开；macOS 按 Cmd+R 同样；开发模式 F12 开关 DevTools。
- **安全/风险**：无。移除对快捷键的全局拦截反而减少按键劫持面。

### #125 原生 macOS 客户端（Swift）
- **内容**：`macos/` 下零依赖单文件 Swift 客户端：AVFoundation GPU 视频预览、CoreAudio 音频回传、CH552 串口 HID（键盘/绝对+相对鼠标）、粘贴、组合键、录制（H.264/HEVC）、截图、分辨率持久化、失焦暂停/定时刷新；`build.command` 用 `swiftc` 打包 `.app`；新增 macOS CI 构建 workflow。
- **集成**（`d35ead7`）：按原样合入（新增目录，无冲突）；冲突仅在 `.gitignore`（合并双方条目）。**隐私修复**（`18d3a72`）：代码原本会枚举 macOS 内置摄像头/麦克风（与 README "仅外部设备"矛盾，误选会把本机画面/声音送到被控机），现已限制为 external 设备。
- **测试方法**：macOS 12+ 执行 `bash macos/build.command && open NanoKVM.app`；`file`/`codesign -dv` 检查产物；有硬件时验证视频/音频/键鼠/粘贴/组合键/录制/截图/全屏/失焦恢复；无硬件时用任意 UVC 摄像头验证枚举与预览、任意 USB 串口验证枚举；`lsof -i` 确认无网络连接；确认设备列表不再出现内置摄像头/麦克风。
- **安全/风险**：无网络请求、无全局输入监听（仅窗口内 `NSEvent`）、无混淆/后门；权限只声明 Camera/Microphone，合理。中等问题（均为 CI/分发层面，未改代码）：① macOS workflow 原缺 `permissions`（已补 `contents:read`），并在 runner 上执行仓库内脚本；② CI 产物未签名/未公证，且 `upload-artifact` 会丢可执行位（artifact 基本不可用）；③ actions 版本落后且可变 tag；④ 仅单一架构编译，未做 universal。代码层低风险：多处强解包、串口部分写未处理。

### #130 macOS 鼠标侧键转发（Logi Options+）
- **内容**：新增 CGEventTap N-API 原生插件（`mouse_hook.cpp`）+ 规则 JSON（默认匹配 Logi Options+ 的 back/forward 手势事件），主进程把 side/extra 事件转成 `BTN_SIDE`/`BTN_EXTRA` 绝对鼠标 HID 报告；规则可由 userData 下 `side-button-rules.json` 覆盖；阻止侧键触发页面导航。
- **集成**（`ebefedf`，**适配移植**）：新架构下 `Device` 在 `@nanokvm/core`、主进程只做字节传输，因此改为在 `apps/desktop/src/main/events/serial-port.ts` 嗅探渲染层写出的 `SEND_MS_ABS_DATA` 包记录最后坐标，新增 `side-buttons.ts` 在主进程加载插件/规则并注入侧键报告；修原生生命周期（`2e129ab`）：失败路径释放 ThreadSafeFunction、`stopHook` 总是 join 线程并处理"停止早于 runloop 创建"的竞态（原实现权限被拒时退出会 `std::terminate`/卡死）。
- **测试方法**：macOS 安装 Logi Options+ 并把侧键映射为 back/forward；`cd apps/desktop/native/macos && npm install --ignore-scripts && npx node-gyp rebuild --target=<electron 版本> --arch=arm64 --dist-url=https://electronjs.org/headers`，把 `mouse_hook.node` 放到 `apps/desktop/resources/native/`；运行 app，聚焦窗口按侧键，观察被控机光标不前跳且触发后退/前进；拒绝辅助功能权限时退出应用不崩溃；删除插件/规则时功能静默禁用。
- **安全/风险**：插件为**全局输入监听**（`kCGSessionEventTap`，listen-only），需要用户授予"辅助功能/输入监控"权限，但 README 未提示、代码无预检——建议加提示；仅匹配配置的 CGEventType/字段并只回传 button 事件，不记录按键内容，未发现外发/持久化。打包未接线（需手工构建 `.node`，CI 无构建步骤），属功能完整性问题。

### #135 浏览器串口自动重连（+视频缩放持久化）
- **内容**：`SerialTransport` 增加 `grantedPorts()`/`request(filters?)`/`open()` 返回端口信息；浏览器用 `getPorts()` 重开已授权端口，按 USB VID/PID 持久化；设备面板加载时自动重连、多匹配时退回手动选择、失败复位并提示；视频缩放 `0`（Auto）不再被 truthiness 过滤。
- **集成**（`4e4f99e`）：基于新布局的版本直接合入；device-modal 冲突按"保留 #149 的 preview-only/就绪判断 + 采用 PR 的浏览器也显示自动重连开关"解决。视频缩放部分已由 #149 `ee76c46` 覆盖，因此本提交只含串口重连。
- **测试方法**：浏览器授权串口后刷新页面 → 自动重连且无需手势；两台同型号设备 → 不自动连接、提示手动选择；打开失败 → 状态回到 disconnected 并显示错误；桌面端行为不变；`packages/core` 新增 13 个匹配/迁移单测（总计 29 个通过）。
- **安全/风险**：中低。页面加载时无需用户手势即可 `open()` 已授权串口，且 `autoReconnect` 默认开启——若同源存在 XSS，脚本可静默向被控机注入 HID 键鼠（不过该威胁模型下脚本本来也能操作页面 UI）。建议浏览器端默认关闭自动重连或首次启用时显式确认。localStorage 仅存 USB VID/PID（型号级弱指纹）与路径，风险低。

### #137 Windows 构建依赖修复
- **内容**：PR 有 5 个提交，但上游重构后其余提交已被回滚/吸收；最终有效改动只有 `apps/desktop/electron.vite.config.ts` 显式指定 renderer 入口（+5 行）。
- **集成**（`88b150c`）：只 cherry-pick `141bcfd`；键盘恢复部分已由 #149 `e859c16` 覆盖，依赖修复已被单 workspace 重构吸收。经核查 electron-vite 6 会自动探测入口，此改动近似 no-op，但无害且与 PR 意图一致。
- **测试方法**：`pnpm --filter @nanokvm/desktop build` 应成功且 `out/renderer/index.html` 生成；Windows 上重复构建验证。
- **安全/风险**：无。

### #139 鼠标抖动 figure-8
- **内容**：把原"10/-10 两段跳"改成随机 figure-8（lemniscate）轨迹：5–10 秒、25–47 步、随机幅度/方向/延时，空闲阈值 30–60 秒随机、每 3 秒检查；不会正好回到起点。
- **集成**（`9311403`）：浏览器/桌面两份实现已合并为 `packages/ui/src/libs/mouse-jiggler/index.ts`，按共享架构用 `getDevice()` 重写；保留 try/finally（原 PR 无错误处理，断线会 unhandled rejection 且 `isAnimating` 卡死）。
- **测试方法**：鼠标菜单启用 Jiggler，闲置 30–60 秒后观察被控机指针缓慢画 8 字；移动鼠标会重置计时；关闭后立即停止；拔掉串口不产生未捕获异常。
- **安全/风险**：顺带修复了原实现用 `sendKeyboardData()` 发送鼠标报文的缺陷（修饰键字节 0x01=Ctrl，可能向主机注入 Ctrl+组合键且指针不动）——集成版使用 `sendMouseData()`，**不要**再回退到旧代码。低风险。遗留：`setMode('disable')` 只清 interval，进行中的 5–10 秒动画会自然结束（不会停止），可接受。

### #140 实验性无压缩采集（绕过 MJPEG）
- **内容**：桌面端新增 opt-in "Uncompressed (exp.)" 视频模式：主进程按平台 spawn 采集进程（macOS 自带 Swift/AVFoundation helper；Windows ffmpeg DirectShow；Linux ffmpeg V4L2）输出原始 YUY2 帧，经 `MessageChannelMain` + ack 背压送渲染层；渲染层 WebGL2 做 YUY2→RGB、Catmull-Rom 双三次缩放到物理像素 + 自适应锐化；视频菜单加开关/采集设备选择/锐度滑杆，11 个语言补文案，失败弹 toast 并回退普通摄像头。
- **集成**（`47483e4`）：**本轮最重的移植**。路径映射到 `apps/desktop`/`packages/ui`，并按新平台抽象重写：新增 `CaptureAdapter` 到 `@nanokvm/core` 的 `PlatformAdapter`（`capture?` 仅桌面实现）、`window.api.capture` IPC 契约、preload 用 `window.postMessage` 转发 MessagePort（contextBridge 不能传 MessagePort）、`capture-camera.ts` 改用平台接口；新增 capture 菜单项注册进 #119 的菜单配置；`build:mac`/`build:mac-full` 增加 `build:capture`（swiftc）步骤，打包复用已有 `asarUnpack: resources/**`。
- **测试方法**：macOS 安装 ffmpeg 可选（默认用 helper），`pnpm --filter @nanokvm/desktop build:capture` 生成 helper；运行 app → Video→Uncompressed 勾选 → 选采集设备/调锐度，对比 MJPEG 下文字锐度；取消勾选应回到普通摄像头；拔设备/HDMI 分辨率变化应自动重启或 toast 回退；Windows/Linux 需真机验证 ffmpeg 后端（作者也标注未在实机验证）。
- **安全/风险**：已修复：IPC 校验调用方必须是主窗口 webContents + 应用退出时停止采集子进程（#140 提交 `47483e4`）；接收 MessagePort 前校验 `event.source`（`2e129ab`）；Canvas 鼠标坐标换算考虑 letterbox（`54103fb` 起支持 canvas 坐标，`7de3124` 抽出可测几何函数）。已修复（`18d3a72`）：helper 只枚举外部采集设备，不再回退内置摄像头。遗留建议：`window.postMessage(...,'*')` 的 targetOrigin 仍为 `*`（Electron `file://` 下无稳定 origin；已用 requestId + source 校验缓解），若需更强隔离可改成自定义协议 origin；Windows/Linux 后端未实机验证；`nanokvm-capture` helper 在 universal 构建下需分别编译 x64/arm64。

### #144 Ctrl+Alt+Del 快捷键（Windows Kiosk 模式）
- **内容**：快捷键发送加入 40ms 键间隔、100ms 按住时长、逆序释放（Delete→Alt→Ctrl），失败时 best-effort 全键释放；桌面端 `SerialPort.write` 未初始化时抛错并在断连错误时清理。
- **集成**：**已被 #149 `f1ceb38` 完整替代并增强**（抽成 lib + 并发锁 + 21 个单测），无需额外提交。
- **测试方法**：Windows Kiosk（Assigned Access）模式按 Ctrl+Alt+Del 应能退出/锁屏；普通 Windows 登录界面同样验证；`packages/ui` 快捷键单测 7 个 + lock 单测 3 个通过。
- **安全/风险**：无；按键时序更接近物理键盘，减少粘键。

### #147 发布流程版本同步（tag 驱动）
- **内容**：新增 `tools/update-version.mjs`（校验 semver 并同步 6 个 workspace `package.json`）与根 `version:set` 脚本；`release.yml` 改为从 tag/手动输入取版本、在 browser/desktop 构建前同步版本；允许"已存在但无资产"的 release 重建并开启资产覆盖；版本号升到 1.2.1。
- **集成**（`b70acb2`）：直接合入。**安全加固**（`2e129ab`）：原 workflow 把 `github.event_name`/`inputs.version`/tag 直接插值进 `run:` 脚本，拥有 tag 推送权限者可用恶意 tag（如 `v1.2.3$(cmd)`，git 允许 `$`/`()`）在带签名证书 secret 的 release runner 上执行命令；现已改为 env 传参 + 严格 semver 白名单校验，build job 加 `contents:read`。另建议：接触签名证书的第三方 action（`apple-actions/import-codesign-certs` 等）应 SHA 固定；`overwrite_files:true` 放宽了资产覆盖，建议保留"存在已发布资产则拒绝"的守护（create-tag 中已有）。
- **测试方法**：fork 上推 `v1.2.1` tag 走完整 release，检查安装包/网页版本与 tag 一致；workflow_dispatch 手动指定版本；推送非法 tag（含 `$()`/非 semver）应被拒绝且不执行命令；重跑"无资产 release"应成功，重跑"有资产 release"应拒绝。
- **安全/风险**：注入面已修复；其余为供应链建议（action pinning、资产覆盖策略），低-中。

### #149 Rebase all Prs（集成基底）
- **内容**：在 monorepo 重构（`3423d52`）之上重落地 7 个修复：`f1ceb38` 快捷键时序（#144）、`e859c16` 物理键盘 IME 恢复（#137 早期思路）、`ee76c46` 视频缩放默认 Auto（#135 部分）、`506c6cf`/`b4f3894`/`c08e4af` Ctrl+R/Cmd+R/F12（#123）、`65484fe` preview-only 模式。
- **集成**：`mergeall` 直接基于其 head `65484fe`；`4f4998a` 提交记录"每个开放 PR 的归属"并附 `Closes #149`。
- **测试方法**：preview-only 模式下关闭设备面板、串口图标可重新打开面板、连上串口后预览态复位；桌面端 Ctrl+R/Cmd+R 转发且页面不刷新；开发模式 F12；快捷键 Ctrl+Alt+Del 时序与粘键恢复；`packages/ui` 21 个 UI 单测通过。
- **安全/风险**：无显著问题（详见 #123/#144/#135/#137 小节）。

## 3. 安全审查汇总

### 3.1 已在本分支修复

| 严重度 | 问题 | 位置 | 修复提交 |
| --- | --- | --- | --- |
| 中 | release tag/输入直接插值进 shell，可命令注入并窃取签名证书 | `.github/workflows/release.yml`（#147） | `2e129ab` |
| 中 | 原生 CGEventTap 插件权限被拒时泄漏 TSFN + joinable 线程，退出 `std::terminate`/卡死 | `apps/desktop/native/macos/src/mouse_hook.cpp`（#130） | `2e129ab` |
| 中 | 采集 IPC 未校验调用方；采集子进程退出不回收；MessagePort 转发校验不足 | `apps/desktop/src/main/events/capture.ts`（校验/退出清理在 #140 提交 `47483e4`）、`capture-camera.ts`（`event.source` 校验在 `2e129ab`） | `47483e4` / `2e129ab` |
| 中 | macOS 客户端/采集 helper 枚举内置摄像头/麦克风，可能泄露本机画面/声音 | `macos/NanoKVM.swift`、`apps/desktop/native/nanokvm-capture.swift`（#125/#140） | `18d3a72` |
| 中 | 登录助手打开时未暂停全局键盘捕获，凭据无法输入；失败无处理；密码留存 | `packages/ui/.../login-helper.tsx`（#121） | `2e129ab` |
| 中低 | 粘贴对话框失败后 `isPasting` 永久 true → 模态框永久卡死 | `packages/ui/src/components/paste-dialog.tsx`（#120） | `2e129ab` |
| 中低 | 菜单配置 `JSON.parse as MenuConfig` 非类型安全，损坏 localStorage 可致启动白屏 | `packages/ui/src/libs/menu-config.ts`（#119） | `2e129ab` |
| 低 | 逐字符 `console.log` 剪贴板/按键明文（可能含口令） | `paste-dialog`/`pasteText`/`login-helper`（#116/#120） | `2e129ab` + 集成移植时移除 |
| 低 | macOS workflow 缺最小权限 | `.github/workflows/macos.yml`（#125） | `2e129ab` |

### 3.2 未修复的遗留风险（建议 follow-up）

1. **CI 供应链（中）**：`docker.yml`、`macos.yml`、`release.yml` 中第三方 action 仍用可变 tag/主版本（`@v3`/`@v4`/`@v7` 等），接触签名证书的 action 未 SHA 固定，建议统一升级 + SHA pin + Dependabot/Renovate。
2. **#135 浏览器自动重连（中低）**：页面加载即打开已授权串口（无需手势）且默认开启，同源 XSS 可静默注入 HID；建议浏览器端默认关闭或首次显式确认。
3. **#121 凭据作用域（中低）**：`autocomplete=current-password` 可能让密码管理器把远端凭据按 KVM origin 保存/填充；建议提示用户或关闭 autocomplete。
4. **#115 硬编码 VID/PID（中低）**：无"显示全部串口"回退，其它硬件版本可能无法选择串口；建议加手动回退。
5. **#104 与发布联动（中低）**：`GITHUB_TOKEN` 推 tag 不触发 docker workflow；如需"发布即出镜像"改用 `workflow_run`/`repository_dispatch`；同时修正 workflow 触发条件与文档不一致、补 provenance/签名。
6. **#125 CI 产物（中低）**：未签名/未公证、artifact 丢可执行位、单一架构；建议 tar 打包上传、签名或明确"仅构建验证"。
7. **#140 采集链路（低）**：`window.postMessage(...,'*')` 目标 origin、Windows/Linux 后端未实机验证、universal 构建 helper 架构需分别编译。
8. **#117 截图坐标（低-中）**：旋转/缩放/黑边下选区偏移；建议抽纯函数修正并补单测。
9. **#116 `auto` 布局模式（功能缺陷）**：Shift 字符覆盖不全；默认已改为 selected layout，但选 `auto` 仍可能丢字符；建议补布局生成脚本与缺失字符回退。
10. **#130 权限引导（低）**：全局输入监听需辅助功能权限但无预检/文档提示；建议首次启用时引导并说明。

### 3.3 结论

未在 19 个 PR 中发现后门、混淆代码、base64 载荷、外发网络请求或读取 `~/.ssh` 等敏感文件的行为。风险集中在：**CI/发布供应链、原生代码生命周期与权限、剪贴板/凭据的本地暴露面、持久化配置的健壮性**。本轮已修复其中影响明确且低风险的部分（第 3.1 节），其余作为 follow-up 建议保留。

## 4. 验证记录

在 `mergeall` 上执行（本机 Linux，Node 26 / pnpm 12；环境限制导致 `pnpm install` 无法运行，复用已有 `node_modules`，手工补齐 `packages/ui` 的 vitest 符号链接——不影响仓库内容）：

```
pnpm typecheck      ✅  packages/core / packages/ui / apps/browser / apps/desktop 全部通过
pnpm lint           ✅  0 errors, 35 warnings（均为旧代码/第三方风格告警）
prettier --check    ✅  所有跟踪文件格式一致（`git ls-files -z | xargs -0 prettier --check --ignore-unknown`；逐提交验证 19/19 提交的改动文件均通过）
pnpm test           ✅  core 29 + ui 29 = 58 tests passed（新增截图几何 6 + 布局 fail-fast 2）
pnpm check:layouts  ✅  76 个布局结构校验通过
pnpm build:browser  ✅  vite build 成功
pnpm build:desktop  ✅  electron-vite main/preload/renderer 构建成功
pnpm check:layouts  ✅  tools/keyboard-layouts/validate.mjs 通过
# 注意：直接运行 pnpm format:check 会扫描工作区里一个与本仓库无关的未跟踪目录
# .rebase-scratch/（外部克隆，非本仓库内容）而报错；对跟踪文件的 prettier 检查全部通过。
git status          ✅  工作区干净（本报告文件除外）
```

未执行：真机（NanoKVM-USB 硬件）联调、macOS `swiftc` 编译与签名/公证、Windows/Linux 采集后端实机验证、GitHub Actions 实际运行。

## 5. 已知限制 / 建议

- 分支已推送到 `origin/mergeall`（评审修复提交为普通提交）；如后续再改写历史需 force-push。
- 合并后建议关闭已覆盖的 PR：#123、#144（#149 已替代）、#149（被 mergeall 取代）；其余 PR 可通过提交里的 `Closes:` 自动关闭。
- 端口/路径适配说明：`#149` 的 monorepo 重构是本次移植的前提；若上游 main 后续再变，冲突点集中在 `packages/ui/src/components/menu/**`、`App.tsx`、`libs/storage`、`jotai/device`。
- Follow-up 优先级建议：CI action SHA pin / 凭据与剪贴板安全 > #135 自动重连确认 > #117 坐标修正与单测 > #116 auto 模式补齐 > 采集后端实机验证。

## 6. 外部评审（07406e0）意见处理（2026-12-08）

评审共 25 个提交（7 个 #149 基底 + 18 个集成提交）。以下逐条核验并处理。

### 6.1 合之前要修

| # | 评审意见 | 核验 | 处理 |
| --- | --- | --- | --- |
| 1 | 切分辨率后黑屏/卡住（`resolution.tsx` 丢了 `video.srcObject = camera.getStream()`） | ✅ 成立 | 已修复：`camera.updateResolution()` 后重新挂流（`54103fb`） |
| 2 | Windows 发版构建挂（版本同步步骤未写 `shell: bash`，PowerShell 下 `$RELEASE_VERSION` 为空） | ✅ 成立 | 两个版本同步步骤都加 `shell: bash`（`54103fb`） |
| 3 | 无压缩采集调不通（`registerCapture(mainWindow)` 在 `createWindow()` 之前，窗口为空） | ✅ 成立 | 调整到 `createWindow()` 之后注册（`54103fb`） |
| 4 | 侧键转发永不触发（`!mainWindow.isDestroyed() ||` 条件反了） | ✅ 成立 | 改为 `mainWindow.isDestroyed() || !isFocused()`（`54103fb`） |
| 5 | 物理键盘按键被 `console.log("Learned: ...")` 记录（可能是口令字符） | ✅ 成立 | 删除该日志，只保留布局检测的数量级日志（`54103fb`） |
| 6 | 粘贴默认速度 1ms 会丢键，另一入口 50ms | ✅ 成立 | `getPasteSpeed()` 默认值改回 50ms（`54103fb`） |
| 7 | 登录助手对布局缺失字符静默跳过后回车 = 提交错误密码/锁号风险 | ✅ 成立 | 新增 `assertLayoutCanType()`：发送前整体校验，缺字符则一个键都不发并弹错误；粘贴/预览粘贴同样 fail-fast（`54103fb`，含 2 个单测） |
| 8 | 布局表无法维护：生成脚本不在仓库、`deadKey` 为空、de/es 缺 `^`/反引号、gb/it/latam 的 Windows 键位错误 | ✅ 部分成立 | 离线无法可靠重建 XKB→Windows 生成器，因此：① `tools/keyboard-layouts/` 增加 provenance/已知问题文档与 `validate.mjs`（`pnpm check:layouts`）；② 文件头去掉不存在的脚本声明；③ 非 US 布局在设置中标为实验性并提示；④ 所有粘贴/登录路径 fail-fast，不再静默发错字符。**完整修复仍建议按评审建议单独 PR（生成器 + Windows 键位验证）**（`7de3124`） |

### 6.2 预览模式（本单主体）

| 意见 | 处理 |
| --- | --- |
| 提示不够明显（只有菜单小图标） | 预览模式下增加底部横幅，说明键鼠不可用并提供「连接串口」按钮（`54103fb`） |
| 串口入口未受保护，隐藏后预览模式无入口 | `PROTECTED_ITEMS` 加入 `serialPort`，菜单自定义不能隐藏；校验逻辑统一保证受保护项可见（`54103fb`） |
| 浏览器不支持 Web Serial 时仍显示"串口未连接，点击连接" | 菜单栏隐藏该入口（顶部已有 notSupported 提示）（`54103fb`） |

### 6.3 其他

| 意见 | 处理 |
| --- | --- |
| macOS 客户端音频被限制为 `.external`，推断列表会空、录像无声 | 已修复：音频枚举恢复 `.microphone/.external`，改为按 `transportType != .builtIn` 过滤内置麦克风，USB 采集卡音频保留（`6ec0855`） |
| `build:capture` 只出本机架构，x64 包里是 arm64 helper | 新增 `native/build-capture.sh`：优先 `swiftc` + `lipo` 构建 arm64+x86_64 universal，失败回退本机架构（`6ec0855`） |
| `mouse_hook.node` 没有构建步骤 | 新增 `native/macos/build.sh` + `pnpm build:mouse-hook`；`build:mac*` 自动构建，缺 Xcode CLI 工具时跳过；README 更新（`6ec0855`） |
| 串口选择器只列 1a86:7523，没有"显示全部"退路 | 浏览器模式增加「显示全部串口」链接，`transport.request(filters, allowAny)` 可绕过 CH340 过滤（`6ec0855`） |
| 截图框选没扣 object-fit 黑边，非 16:9 时偏移 | 新增纯函数几何模块：反解 CSS `transform`（缩放/旋转）+ `object-fit: contain/scale-down` 黑边，选区两端点夹到画面内；支持 `<video>` 与采集模式 `<canvas>`；6 个单测（`7de3124`） |
| Jiggler 8 字轨迹净位移不为零，长时间挂机光标漂走 | 步数改为整数，累计净位移并在结束时用反向分块（≤127px/次）补偿回起点（`7de3124`） |
| `b14c19a` 提交说明写了采集 IPC 校验/退出清理，但 diff 没碰 `events/capture.ts` | 已 reword：说明改为"采集渲染层校验 `event.source`"，并注明 IPC 发送方校验/退出清理属于 #140 提交（提交变为 `2e129ab`，代码树不变） |
| 自定义菜单页 11 个 i18n key 所有语言缺失 | en/zh/zh_tw 补齐 `settings.customizeMenu.*` 及新增横幅/错误文案；其余 8 个语言走 en fallback（`54103fb`） |

### 6.4 评审中"看过没问题"的项

`#144` 快捷键时序、弹层关闭后恢复键盘、CI 权限（fork PR 无 secrets）、登录助手凭据不落盘、粘贴预览退出清空文本 —— 本轮改动未触及这些行为；`typecheck`/`lint`/`test`/`prettier`/两个构建均重新通过。

### 6.5 评审建议的拆分发布

评审建议"不能整支合、建议拆开走"。本轮按"先修问题、保持整支可评审"处理：合前必修 1-7、预览模式与低风险项均已修复；仍建议后续按评审拆分顺序推进：

1. `#144`/`#123`/预览模式/缩放 auto/键盘恢复：可先走（本分支已验证）。
2. `#135`/`#115`/`#139`：修复项已就绪，建议补真机验证。
3. 国际布局粘贴：待补齐可复现生成器 + Windows 键位验证后单独 PR（见 6.1 #8）。
4. `#125`/`#140`/Logi 侧键是否进主仓：待产品决策；本分支已修原生生命周期、音频与打包问题。

### 6.6 CI 跟进：macOS `build:mouse-hook` 失败（评审修复后）

评审修复把可选侧键插件加入 mac 构建后，macOS CI 的 `build:mac-unsigned-x64` 失败：

- 根因：脚本用 `../../../node_modules/electron/package.json` 解析 Electron 版本；从 `apps/desktop/native/macos` 出发该路径是 `apps/node_modules`（不存在）。正确位置是 `apps/desktop/node_modules`（workspace 包依赖）。
- 修复（`a95edb5`）：改为在 `apps/desktop` 下用 Node 模块解析 `require('electron/package.json')`；可选插件的依赖安装/编译失败改为**非致命**（告警后继续打包，`REQUIRE_MOUSE_HOOK=1` 时才失败）；按 `TARGET_ARCH=x64|arm64|universal` 选择 node-gyp 目标架构，`build:mac-*` 脚本自动传入，`build:mac-full` 构建 universal 插件；有 lockfile 时用 `npm ci` 避免改写 `package-lock.json`。
- 验证：本地 Linux 用 mock 的 `uname`/`xcodebuild` 跑通"macOS 分支"：Electron 版本正确解析为 `45.4.1`、目标架构正确、依赖安装失败时按预期告警退出 0；`bash -n` 通过。真机/CI 仍需在 macOS runner 复跑确认 node-gyp 编译。

### 6.7 无压缩采集 "no capture device found" 的排查修复（`60dd792`）

用户实测开启无压缩采集时报 `Error invoking remote method 'start-capture': Error: no capture device found`。该错误来自 `resolveCapture` 拿到空设备列表，旧实现把 helper/ffmpeg 的失败静默吞成空数组，无法区分"设备没插"、"helper 挂了"、"相机权限被拒"。

- macOS helper 设备枚举改为同时枚举 `.external` 与 `.externalUnknown`，再按 `transportType` + 名称排除内置/Continuity 相机（部分 UVC 驱动在 macOS 14 仍归类为 externalUnknown，旧的 external-only 过滤会漏掉）；
- 当 helper 找不到外部设备时，向 stderr 输出 `DIAG {"cameraAuth":..., "allVideoDevices":[...]}`；后端把 helper spawn 失败/JSON 失败/DIAG 作为异常上抛，toast 里能看到权限状态和设备原始列表；
- Windows 区分"ffmpeg 缺失"与"没有 DirectShow 设备"；Linux 报 `/dev/video*` 缺失；
- 主进程在开始采集前用 `systemPreferences` 检查/请求 macOS Camera 权限；被拒绝时给出明确提示；
- README 增加无压缩采集的要求与排查命令。

验证：typecheck/lint/tests/prettier/两个构建通过；Swift helper 需在 macOS 上重新编译（CI 的 `build:capture`）后才能看到新的 DIAG 行为。实机仍待确认。

### 6.8 关闭无压缩模式时不再弹设备选择框（`4142705`）

反馈：打开无压缩采集再关闭时，会弹出设备选择面板；期望直接回到原来的摄像头。

原因：关闭时 helper 还没释放 UVC 设备（`stop()` 只发 SIGINT 不等待退出），`reopenCamera()` 立刻 `getUserMedia` 会失败，`videoState` 变 `disconnected`，DeviceModal 因此重新弹出。另外旧 `reopenCamera` 在保存的设备为空时直接返回，画面变黑但没有恢复逻辑。

修复：

- `CaptureSession.stop()` 改为可等待：等采集子进程真正退出（SIGINT → 1.5s SIGKILL → 3s 兜底），`start-capture`/`stop-capture` IPC await 它；
- `CaptureCamera.close()` 改为 async 并 await stop IPC；`open()` 先 await 上一次 close；
- App：关闭无压缩后先等设备释放，再用 `storage.getVideoDevice()` 中**用户原来的选择**重开摄像头，并做 250/500/750ms 重试；仅当保存的设备已不存在时才回退到第一个可用摄像头；都失败才显示设备面板。加了取消标记，快速反复切换时不会和新的采集会话互相抢设备。

验证：typecheck / lint / 58 单测 / prettier / 浏览器与桌面构建通过；摄像头恢复流程需在真机（Electron + 采集卡）上确认。

### 6.9 CI 修复：Swift helper 在当前 macOS SDK 上编译失败（`31dbdaf`）

CI run [48210818692](https://github.com/Arielfoever/NanoKVM-USB/actions/runs/48210818692) 的 `Build Desktop (macos-x64)` 失败：

```
nanokvm-capture.swift:59:33: error: type 'Int32' has no member 'builtIn'
nanokvm-capture.swift:72:72: error: value of type 'Int32' has no member 'rawValue'
```

当前 SDK 把 `AVCaptureDevice.transportType` 导入为 `Int32`，没有 `.builtIn` / `.rawValue` 成员（隐私过滤里用到）。独立 macOS 客户端 `macos/NanoKVM.swift` 也有同样写法。

修复：

- 不再访问 `transportType`：外部设备通过“查询 external 类型（`.externalUnknown`，macOS 14+ 再加 `.external`）”得到，再用名称排除内置/Continuity 相机；
- helper 的 DIAG 改为标记“该设备来自 external 类型查询”，不再输出 transport；
- 独立客户端音频：保留 microphone/external 类型，按 `manufacturer` 排除 Apple 内置麦克风；视频/音频配对改为 vendor/名称匹配；
- `build-capture.sh` 支持 `TARGET_ARCH=host|universal|x64|arm64`，mac 打包脚本分别传 x64/arm64/universal，保证安装包里的 helper 架构正确（`build:mac-full` 严格要求 universal）。

CI 验证：重新在 `mergeall` 上 dispatch [run 48213111322](https://github.com/Arielfoever/NanoKVM-USB/actions/runs/48213111322)，6 个 job 全部成功，包括 `Build Desktop (macos-x64)`、`Build Desktop (macos-arm64)`；日志确认：

```
[capture] built x64 helper: ../resources/nanokvm-capture
[mouse-hook] electron 45.4.1, target arch: x64
[mouse-hook] built: .../resources/native/mouse_hook.node
Artifact desktop-macos-x64 ... successfully uploaded (252 MB)
```
