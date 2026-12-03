# Meadow & Forest Night

Antigravity「草墨石砚 / 幽林深色」配色，移植到 Orca，含 app 主题与终端主题。

| 主题 | base | 主色 | 背景 |
|---|---|---|---|
| 草墨石砚 Meadow | light | `#386B4B` | `#F4F7F2` |
| 幽林深色 Forest Night | dark | `#469155` | `#0B110E` |

## 切换

设置 → 外观 → 主题，选「草墨石砚 Meadow」或「幽林深色 Forest Night」；终端主题在终端设置里单独选。

## 对话输入框与设置侧栏补丁

Orca 的主题 token 白名单不包含 `--chat-composer-*`，因此 `install.ps1` 会调用 `patch-orca-chat.ps1`，直接给实际加载的 `app.asar.unpacked/.../client-*.css` 追加覆盖：

- 失焦：边线 `#469155`（Forest Night 主绿），底色 `#16291D`
- 聚焦：边线提亮到 `#5CB870`（Forest Night ring），并加 `2px` 半透明绿 `outline`，偏移 `2px`
- 设置侧栏：`border-worktree-sidebar-divider` 默认取接近纯白的 `--worktree-sidebar-foreground`，这里改回 `#243029`；搜索框焦点环保持 Orca 原样

Orca 会按 `app.asar` 头里的 `integrity` 校验 unpacked CSS；脚本写完后会同步该哈希，避免出现「文件已改、页面仍加载旧缓存」。Orca 升级会替换 `app.asar` 和 CSS 文件名，升级后重新执行 `install.ps1`（或单独执行 `patch-orca-chat.ps1`），再按提示 `Ctrl+R` 重载窗口。

## 色值来源

界面 token 取自 Antigravity 皮肤变量（`user/custom.css` 的 meadow / forest-night 块），语法色取自上游皮肤的 `--syntax-*`：

| token | Meadow | Forest Night |
|---|---|---|
| `--background` | `#F4F7F2` | `#0B110E` |
| `--editor-surface` | `#FCFEFB` | `#0B110E` |
| `--card` / `--popover` | `#FCFEFB` | `#1E2823` |
| `--sidebar` | `#EBF0EA` | `#112820` |
| `--sidebar-border` | `#D4DCD4` | `#20372F` |
| `--border` / `--input` | `#C9D6C9` | `#243029` |
| `--foreground` | `#141614` | `#EAF3EF` |
| `--sidebar-foreground` | `#1E221F` | `#EAF3EF` |
| `--muted-foreground` | `#5C635D` | `#D3DBD4` |
| `--primary` | `#386B4B` | `#469155` |
| `--ring` | `#386B4B` | `#5CB870` |

语法色：Meadow 直接使用上游 `--syntax-keyword` `#256847`、`--syntax-string` `#357A42`、`--syntax-function` `#2B629E`、`--syntax-constant` `#685094`、`--syntax-class-name` `#8F5B24`；Forest Night 上游没有语法色板，按同一语义关系在森林色系里重排（关键字 `#7FCF9A`、字符串 `#A8D96B`、函数 `#86C0EE`、常量 `#C0A2E8`），都保证在 `#0B110E` 上对比度 ≥ 4.5:1。

`tokenColors` 的 scope 结构与官方 `stablyai.orca-github-vscode-theme` 完全一致，只换色值。

编辑器 tab 栏另有 6 个派生 token 覆盖（Orca 默认从 `--foreground` / `--card` 混合出来，中性灰会跟主题脱节）：

| token | Meadow | Forest Night | 作用 |
|---|---|---|---|
| `--tab-bar` | `#E6EDE5` | `#1A2620` | tab 栏容器底色（默认 `--card`，会漏出白色顶条） |
| `--tab-inactive` | `#E6EDE5` | `#1A2620` | 未选中 tab 底色（默认 `foreground 8% + card`） |
| `--tab-active` | `#FCFEFB` | `#1E2823` | 选中 tab 底色（默认跟随 `--tab-bar`） |
| `--tab-active-indicator` | `#386B4B` | `#469155` | 选中 tab 底部 2px ink 线（默认 `--foreground`，即黑线） |
| `--tab-status-ink` | `#386B4B` | `#469155` | 状态 ink 线 |
| `--workspace-tab-row-height` | `36px` | `36px` | tab 行高 |

## 视觉验证与限制

用「应用主题 + 终端主题」两处设置都切到本插件后，实测各区域（1668×956 窗口截屏 + 像素统计算法）：

| 区域 | Meadow | Forest Night | 状态 |
|---|---|---|---|
| 左侧栏 | `#EBF0EA` | `#112820` | 跟随 |
| 聊天主区背景 | `#F4F7F2` | `#0B110E` | 跟随 |
| 卡片 / 弹层 | `#FCFEFB` | `#1E2823` | 跟随 |
| 终端 | `#F4F7F2` | `#0B110E` | 跟随（需单独选终端主题） |
| 聊天内 markdown 代码块 | `#F0F0F8` | `#F1F1F1` | **固定浅底，不跟随** |

标题栏与状态栏的分隔线走 `.titlebar{border-bottom:1px solid var(--border)}` 和底部同一条，所以 `--border` 就是它们的颜色。Antigravity 原值在深色下是 `#2D342E`，压在 `#202420` 上几乎读成黑线，因此两套主题都单独调过：

| token | Antigravity 原值 | 本主题 | 说明 |
|---|---|---|---|
| `--border`（Meadow） | `#D6DDD6` | `#C9D6C9` | 加深一档，线条有存在感又不抢内容 |
| `--border`（Forest） | `#2D342E` | `#243029` | 提亮到可辨识的绿调 |

聊天主区的背景走 Orca 的 `--chat-canvas → --chat-source-background → var(--background)` 派生链，只有在主题**完整应用**后才生效。`orca plugin install .` 只更新磁盘内容、不会重刷已应用的界面；改完 token 后必须重新在设置里选一次主题，或执行 `orca plugin dev reload`，否则会看到「侧栏已变、聊天区还是旧的」这种半生效状态。

代码块背景来自 Orca 内部 markdown 渲染的 `.markdown-light`，不在插件 `contributes.themes[].tokens` 的 20 个白名单 key 内（`--chat-*` 写进去会被 `orca plugin validate` 报 `Invalid key in record`），因此无法通过主题覆盖。

## 开发

```sh
orca plugin validate .
orca plugin install .
orca plugin dev reload    # 让已应用的主题立即重刷
```

改了内容要重新 `orca plugin install .` 才会同步到 Orca。

插件 id 不能以 `orca-` 开头——那是官方插件的保留前缀，安装会被拒绝。
