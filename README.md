# NVazenMenu

> Windows 11 风格开始菜单，定制自 [Fenestra Menu 11](https://github.com/naykkalak/fenestra-menu-11)（作者 naykkalak）。
> A Windows 11 style start menu for KDE Plasma, customized from [Fenestra Menu 11](https://github.com/naykkalak/fenestra-menu-11) by naykkalak.

![Plasma 6](https://img.shields.io/badge/Plasma-6.0%2B-blue)

NVazenMenu 是我（AzenDev2026）为自己的 NVazen Linux 定制的启动器，基于 Fenestra Menu 11 修改，保留原插件 ID（`org.fenestra.menu11`）。

## ✨ 与原版的区别

1. **推荐区域更简洁** — 主页「推荐」里的文档只显示文件名，不再显示「日期 · 文件夹」副标题（点「显示全部」进入完整页面后详细信息仍然可见）。
2. **系统信息面板** — 原版搜索框右侧的 KDE Connect 移动面板替换为系统信息面板，显示：
   - 发行版、主机名、用户名
   - 内核版本、KDE Plasma 版本、会话（Wayland/X11）
   - CPU、内存、GPU、磁盘（根分区）、架构、运行时间
   - 信息每 5 秒自动刷新，由 `contents/ui/code/system-info.sh` 收集
3. **改名 NVazenMenu** — 显示名称、关于窗口、设置界面、底部主题文字均已更新。

## 📦 安装

```bash
mkdir -p ~/.local/share/plasma/plasmoids
cp -r org.fenestra.menu11 ~/.local/share/plasma/plasmoids/
systemctl --user restart plasma-plasmashell.service
```

> 注意：目录名必须保持 `org.fenestra.menu11`（插件 ID 未改，以保证已有收藏和设置不丢失）。

然后在面板上右键 → 进入编辑模式 → 添加部件 → 找到 **NVazenMenu** 即可。

## 🔧 开发提示

- 修改 QML 后需要 `systemctl --user restart plasma-plasmashell.service` 才会生效。
- 检查运行错误：`journalctl --user -u plasma-plasmashell.service -f`
- 语法检查（qmllint 不在 PATH 中时用完整路径）：`/usr/lib/qt6/bin/qmllint <file>.qml`

## 📄 许可证

GPL-3.0-or-later。基于 [Fenestra Menu 11](https://github.com/naykkalak/fenestra-menu-11)（GPL-3.0+），其又基于 Menu 11 Next by Eisteed 和 Menu 11 by adhe（GPL-2.0-or-later）。
