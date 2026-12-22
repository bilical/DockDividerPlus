<p align="center"><img src="./AppIcon.png" width="108" alt="DockDividerPlus"></p>
<h1 align="center">DockDividerPlus</h1>
<p align="center">给 Mac 程序坞加几条可以拖动的竖线，把常用 App 分组。</p>
<p align="center"><a href="./README.md">English</a> · <strong>简体中文</strong></p>
<p align="center"><a href="https://github.com/bilical/DockDividerPlus/releases/latest/download/DockDividerPlus.dmg"><strong>下载 DMG 安装包</strong></a> · <a href="https://github.com/bilical/DockDividerPlus/releases/latest/download/DockDividerPlus.zip">ZIP 压缩包</a> · <a href="https://github.com/bilical/DockDividerPlus/releases/latest">更新说明和 SHA-256 校验值</a></p>

**macOS 13 及以上 · Apple Silicon 和 Intel · MIT 开源**

办公软件集中放在中间，聊天工具排在右边，用竖线隔开，扫一眼就能找到。竖线会跟随程序坞移动、放大和隐藏。排好后就可以退出工具，无需后台常驻、联网或辅助功能权限。

## 安装和使用

1. 打开 DMG，将 **DockDividerPlus** 拖入「应用程序」，然后推出磁盘映像。
2. 打开工具，点「添加一条」。程序坞会短暂重启，新竖线出现在最后一个固定 App 旁边。
3. 把竖线拖到两组 App 之间。需要几条就添加几次，排好后点「完成」。
4. 想移除时，把竖线拖出程序坞，看到「移除」再松手。

界面会根据系统首选语言显示中文或英文。发布版使用临时签名（ad hoc signing），未经 Apple 公证。如果 macOS 阻止打开，可检查源码后在本机编译。

## 原理和限制

每条竖线都是一个微型 App 的图标，误点后会立即退出。每条线**占用一个完整图标位**。建议将程序坞放在屏幕底部，移到左右两侧后竖线仍会保持竖直。

工具在 `~/Library/Application Support/DockDividers.noindex/` 生成占位 App，向当前用户的程序坞配置追加一项，然后重启程序坞。工具会尝试注销新占位 App 的 Launch Services 注册记录，减少聚焦搜索中的重复项。聚焦仍可能显示缓存条目。程序坞配置格式和注册行为没有公开的兼容性保证，系统升级后可能变化。

**完整卸载**时，先把所有竖线拖出程序坞，再删除工具和上述目录。先删除目录可能导致程序坞出现问号。

## 本机编译和校验

Mac 需安装 Xcode 命令行工具和 Ruby。在仓库根目录运行以下命令。

```sh
bash build.sh
(cd dist && shasum -a 256 -c SHA256SUMS)
```

脚本会编译双架构程序，在临时目录中测试占位 App 的生成、签名、复用和编号选择，测试不会修改你的程序坞。DMG、ZIP 和校验文件保存在 `dist/`。校验下载包时，把同一版本的 SHA256SUMS 和 DMG 放在一起，在该目录执行 `grep 'DockDividerPlus.dmg$' SHA256SUMS | shasum -a 256 -c -`。

## 参与项目

[反馈问题](https://github.com/bilical/DockDividerPlus/issues)时请附上 macOS 版本、芯片型号和程序坞位置。提交 Pull Request 后会自动编译和测试。发布新版时，在 main 分支同步更新 VERSION 和 RELEASE.md，自动发布流程会跳过已有版本。

竖线图标的思路来自 [DockSeparator](https://github.com/DeromirNeves/DockSeparator)，本项目使用 Swift 和 C 独立实现。采用 [MIT 许可证](LICENSE)。
