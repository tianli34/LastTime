# 上次 · App 图标

主视觉使用应用现有的暖纸白 `#FAF7F1`、墨色 `#2A2420`、陶土橘 `#C2704F` 和鼠尾草绿 `#6E8F7B`。

图形含义：
- 未闭合的循环轨迹：生活中重复发生的偶尔事件。
- 陶土橘节点：最近一次发生的记录。
- 中央指针：时间与距上次的间隔。

`app_icon.svg` 是唯一设计源文件。修改它之后，在仓库根目录执行：

```bash
python -m pip install pillow cairosvg
python scripts/generate_app_icons.py
```

脚本会生成 Android 五档 `mipmap` 图标，以及 iOS `AppIcon.appiconset` 的 PNG 和 `Contents.json`。
