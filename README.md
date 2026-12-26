# 知识🔒

一款用 **Godot 4.8** 制作的俯视角卡牌解谜游戏。

探索六个主房间与三条隐藏长条密室，把卡牌放入壁画、门锁、书架、水晶球、石像与设置区，利用「问号2」的冰霜、「问号3」的房间旋转和「问号4」的时间回溯，找出每张卡牌真正的用途。

## 在线游玩

**https://name-xxx.github.io/Hs-Knowledge_Lock/**

网页版支持桌面浏览器，需要 WebGL 2；首次加载约需下载 60 MB 游戏资源。建议使用键盘游玩。

## Windows 版

从 [Releases](https://github.com/Name-XXX/Hs-Knowledge_Lock/releases/latest) 下载免安装的 `Hs_Knowledge.exe`，双击运行。

## 操作

| 按键 | 功能 |
| --- | --- |
| W / A / S / D | 移动 |
| E | 互动 |
| B | 打开 / 收起牌库 |
| Shift | 疾跑（获得「疾跑」后） |
| F11 | 切换全屏 |
| Esc | 关闭当前界面 |

游戏没有中途存档，关闭后会从开始界面重新开始。

## 从源码运行

用 Godot **4.8** 打开 `project.godot`，按 F5 运行主场景。

```powershell
# Windows 导出
godot --headless --export-release "Windows Desktop" "build/Hs_Knowledge.exe"

# Web 导出（输出目录直接作为 GitHub Pages 站点）
godot --headless --export-release "Web" "docs/index.html"
```

## 项目结构

- `scenes/`、`scripts/` — 主场景、玩法脚本与各类界面
- `assets/` — 卡牌、字体、音效与界面素材
- `shaders/` — 卡牌与房间效果着色器
- `docs/` — 已导出的 Web 版本，由 GitHub Pages 提供在线游玩
- `卡牌依赖关系.txt` — 卡牌效果与机关依赖的设计记录
- `机关默认.txt`、`游戏设计草稿.txt` — 机关默认状态与设计草稿

## 说明

- 游戏内所有卡面与房间画面均为实时绘制或使用仓库内素材。
- 字体授权见 `assets/fonts/OFL.txt`。
- 网页版由 GitHub Pages 托管；Windows 版通过 Releases 提供，不把 129 MB 的可执行文件直接提交进 Git 历史。
