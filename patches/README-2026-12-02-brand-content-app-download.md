# 2026-12-02 部署记录：关于我们/页脚内容（白皮书）、App 下载修复、全站旧品牌清理

本记录对应线上 https://vexus.us.com 的 2026-12-02 变更，代码/前端产物已同步至本仓库对应路径。

## 一、变更内容

### 1) 「关于我们 / 公司简介」按 Vexus Whitepaper 重写
- 数据表 `jiaoyipan.T_CMS`，`CONTENT_CODE=020`：
  - `zh-CN`（简体）、`CN`（繁体）、`en`（英文）替换为白皮书新文案；
  - 其它语言保留原译文结构，仅将旧品牌 `Kelubit` → `Vexus` 替换（含 Kelubit Japan / Kelubit 钱包）。
- 页面：`/#/aboutUs`。

### 2) 页脚空白页面补全（三语）
- `T_CMS` 新增 `CONTENT_CODE`：
  - `2001` 风险声明、`2002` 隐私保护、`2003` 新手指导、`2004` 温馨提示、`2005` 购置与转换USDT；
  - 每项含 `zh-CN` / `CN` / `en`，共 15 条记录。
- SQL 见 `deploy/sql/2026-12-02-vexus-content-update.sql`。

### 3) App 下载修复
- 原因：下载页只有 Android APK（Windows 下载后无法打开）；二维码图片指向旧域名 `www.angelexs.com`。
- 修复（`frontend/zcx/` 已同步）：
  - 新增 Windows 桌面客户端：`app/Vexus-Desktop-2.0.1-x64-setup.exe`（27,396,071 B，SHA-256 `2970fc8edbb5ab4c1028c4ad9574dbacb4836e802957db2a45ffc27a8867de5d`）+ `.sha256`；
  - PC 页「下载 Windows 客户端」为主按钮，Android APK 标注仅限 Android，保留 iPhone 添加到主屏幕与 WAP；
  - 重做三语二维码：`images/dw.png → /app.html`、`images/dw-cn.png → /app-cn.html`、`images/dw-ft.png → /app-ft.html`；
  - 更新 `app.html` / `app-cn.html` / `app-ft.html` 三语页面。

### 4) 全站旧品牌清理
- `T_CMS` 旧品牌残留 0；
- PC 前端 `js/app.71218f6a.js` 及 4 个懒加载 chunk 中 `Angel` / `DEMO` / `angelexs` / `www.XXXX.com` → `Vexus` / `www.vexus.us.com`：
  - 旧 chunk 文件删除，新 hash 文件：`js/chunk-31abd090.c4f9a629.js`、`js/chunk-33d201d8.e77afa44.js`、`js/chunk-6d22b594.88fb68e0.js`、`js/chunk-cf6d724e.2f0474a8.js`；
  - `js/app.71218f6a.js` 内 webpack mapping 已更新；`index.html` 的 prefetch 链接与缓存版本（`v=20261202c`）已更新；
- `wap/index.html` 旧币种注释清理；
- 保留：行情数据中的交易对 **KELUBIT/USDT**（`T_ITEM` 数据，非文案；如需处理需运营确认）。

### 5) 后台客服快捷回复重设计（第一轮需求）
- `source/admin/src/main/webapp/online_chat_new.jsp` 已同步为线上最终版本（md5 `6a6d25291cb82d353624a08942fc2c3f`）。

## 二、线上部署位置

| 内容 | 线上路径 |
|---|---|
| PC/WAP 前端根目录 | `/www/wwwroot/vexus/site/` |
| 客服快捷回复 JSP | `/opt/vexus/tomcat9/webapps/admin/online_chat_new.jsp` |
| 二维码（nginx `/images/` 实际目录） | `/www/wwwroot/vexus/images/{dw.png,dw-cn.png,dw-ft.png}` |
| CMS Redis 缓存 | `127.0.0.1:6382`，键 `CMS_LANGUAGE_CONTENTCODE_*` / `CMS_LANGUAGE_*` |
| Tomcat | `systemctl restart vexus-tomcat`（启动时重建 CMS 缓存） |

## 三、备份与回滚

- CMS：`/www/backup/T_CMS_before_vexus_content_20261202_043514.sql`
- 前端旧 chunk / app.js：`/www/backup/vexus-old-chunks-20261202_050250/`
- 下载页与二维码：`/www/wwwroot/vexus/site/app*.html.bak-brandfix-*`、`/www/wwwroot/vexus/images/dw*.png.bak-brandfix-*`
- `index.html`：`/www/wwwroot/vexus/site/index.html.bak-*`
- 回滚步骤：恢复上述文件 → 导入 CMS 备份 SQL → 重启 `vexus-tomcat` 重建缓存。

## 四、验收（2026-12-02）

- 站点页面/品牌检查 15/15：首页、C2C、关于我们、风险声明、隐私保护、新手指导、温馨提示、购置USDT、使用条款、服务协议、WAP 无旧品牌、正文正常、无 JS 报错、无资源 404；
- App 下载页 14/14：Windows 客户端 200 / 27,396,071 B、APK 200、二维码解码正确、PC/手机分支正确；
- 后台客服快捷回复回归 6/6；
- `T_CMS` 旧品牌残留 0；新增 15 条三语记录；前台 API 返回新内容；
- 修改后前端 JS 通过 `node --check`。
