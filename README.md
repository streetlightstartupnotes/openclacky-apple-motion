# 🍎 OpenClacky WebUI 动效优化包

为 [OpenClacky](https://github.com/clacky-ai/openclacky) 注入 Apple HIG 风格的交互动效系统。

## 效果

- **面板切换无闪烁** — 解决 display + keyframe 同一帧导致的双闪问题
- **Apple 缓动曲线体系** — ease-out / ease-in / spring-press 全套
- **侧边栏 hover 上浮** — 项目随光标流动，有触感
- **会话三点菜单** — accordion 弹出，带 shrink-fade 退场
- **发送按钮按压反馈** — 物理按键隐喻，mousedown 下压 + spring 回弹
- **搜索面板 accordion** — max-height + opacity + translateY + scaleY 四维联动
- **Load-more 交错入场** — 新条目依次浮现
- **accessibility** — 完整 `prefers-reduced-motion` 支持

## 安装

```bash
# 1. 下载
git clone https://github.com/streetlightstartupnotes/openclacky-apple-motion.git
cd openclacky-apple-motion

# 2. 在你的 openclacky 项目目录执行
cd /path/to/your/openclacky/project
bash /path/to/openclacky-apple-motion/install.sh
```

安装脚本自动：定位 gem → 备份原文件 → 兼容性检查 → 应用 patch → 触发 Rails 热重载。

**不需要重启服务。**

## 恢复

```bash
cp /tmp/apple-motion-backup-*/app.css /tmp/apple-motion-backup-*/app.js /tmp/apple-motion-backup-*/sessions.js $(bundle show clacky)/lib/clacky/web/
```

## 原理

使用 `patch` 增量打补丁（非覆盖文件），兼容不同版本。安装前 dry-run 检查，不匹配则安全退出，不破坏任何文件。

## License

MIT
