#!/bin/bash
# ============================================================
# 🍎 Apple HIG Motion System for OpenClacky — 一键安装
# ============================================================
# 用法:
#   1. cd 到你的 openclacky 项目目录
#   2. bash /path/to/apple-motion/install.sh
#
# 原理: 用 patch 增量打补丁，不覆盖整个文件，兼容不同版本。
# ============================================================
set -e

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
SKIP_RELOAD=false
[[ "$1" == "--no-restart" ]] && SKIP_RELOAD=true

echo -e "${GREEN}🍎 Apple HIG Motion System v2.0${NC}"
echo ""

# 1. 定位 gem
GEM_PATH=$(bundle show clacky 2>/dev/null || echo "")
if [ -z "$GEM_PATH" ]; then
  echo -e "${RED}✗ 找不到 clacky gem，请先 bundle install${NC}"
  exit 1
fi
echo -e "  Gem: ${YELLOW}$GEM_PATH${NC}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PATCH_FILE="$SCRIPT_DIR/apple-motion.patch"

if [ ! -f "$PATCH_FILE" ]; then
  echo -e "${RED}✗ 找不到 patch 文件: $PATCH_FILE${NC}"
  exit 1
fi

# 2. 备份
BACKUP="/tmp/apple-motion-backup-$(date +%s)"
mkdir -p "$BACKUP"
cp "$GEM_PATH/lib/clacky/web/app.css" "$BACKUP/"
cp "$GEM_PATH/lib/clacky/web/app.js" "$BACKUP/"
cp "$GEM_PATH/lib/clacky/web/sessions.js" "$BACKUP/"
echo -e "  Backup: ${YELLOW}$BACKUP${NC}"

# 3. Dry-run 检查
echo ""
echo "  检查兼容性..."
cd "$GEM_PATH"
DRY_RUN=$(patch -p2 --dry-run < "$PATCH_FILE" 2>&1) || true

if echo "$DRY_RUN" | grep -qi "FAILED\|rejected\|malformed"; then
  echo -e "${RED}✗ Patch 不兼容当前版本${NC}"
  echo ""
  echo "$DRY_RUN" | grep -i "FAILED\|Hunk\|rejected" | head -20
  echo ""
  echo -e "${YELLOW}可能原因: 你的 openclacky 版本与补丁基线差异过大${NC}"
  echo -e "已备份原始文件到: $BACKUP (无需恢复，尚未修改任何文件)"
  exit 1
fi

echo -e "  ${GREEN}✓ 兼容性检查通过${NC}"

# 4. 应用 patch
patch -p2 < "$PATCH_FILE" 2>&1
echo -e "${GREEN}✓ Patch 已应用 (3 files)${NC}"

# 5. 重启
if $SKIP_RELOAD; then
  echo -e "  已跳过重启"
else
  touch "$GEM_PATH/lib/clacky.rb"
  echo -e "${GREEN}✓ 已触发 Rails 热重载${NC}"
fi

echo ""
echo "============================================"
echo -e "${GREEN}安装完成。${NC}"
echo ""
echo "改动内容:"
echo "  • Apple 风格缓动曲线体系"
echo "  • 面板切换无闪烁"
echo "  • 侧边栏 hover 上浮动画"
echo "  • 会话三点菜单 accordion 弹出"
echo "  • 发送按钮按压反馈"
echo ""
echo -e "恢复命令: cp $BACKUP/* $GEM_PATH/lib/clacky/web/"
