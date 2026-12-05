# 2026-12-04 ~ 2026-12-05 更新归档（Vexus）

本目录归档 2026-12-04 至 2026-12-05 线上更新，仓库内已同步对应的前端资源、后台 JSP 与 Java 源码补丁。

## 一、行情 / 实时数据

- **行情 500 修复**：`source/comm/Hobi/src/project/data/model/Realtime.java`、`source/comm/Hobi/src/project/data/job/GetDataJob.java`；适配器补丁 `binance_adapter.py`（本目录）。
- **行情列表按币种价格从高到低排序**：`source/comm/Hobi/src/project/web/api/RealtimeController.java`（未传 `order` 参数时默认按 `close` 降序；`order=asc/desc` 仍按涨跌幅排序）。

## 一（补充）、realtime 服务（Flask，端口 5006）

- **多语言翻译接口升级**：`patches/realtime_service.py`（已更新）
  - `POST /translate` 返回增加 `langs`（每条消息识别到的源语言）；
  - 新增 `GET /translate_text?target=&text=`，返回纯文本 + `X-Source-Lang` 响应头；
  - 语言映射扩展（de/pl/en/cs/sk/hu/ro/hr/sl/sr/bg/fr/it/es/pt/nl/da/sv/no/fi/ru/uk/tr/ja/ko/vi/th/ar/he/id/hi 等，zh* 归一为中文）。
- 相关脚本归档：`alpaca_sse.py`、`binance_adapter.py`（行情 500 修复所用适配器）。

## 二、前台（frontend/zcx）

- **所有时间固定显示欧洲时区**（Europe/Berlin，格式 `DD.MM.YYYY HH:mm` / 短格式 `DD.MM HH:mm`）：`index.html`、`wap/index.html`、`source/admin/src/main/webapp/include/head.jsp`。
- **PC 底部图片恢复 + 高清**：`index.html`、`js/chunk-91e00e56.imgfix20261204c.js`、`img/bottom-icon-4.hd20261204.webp`、`img/bottom-icon-5.hd20261204.webp`、`img/bottom-icon-4.restore20261204a.svg`、`img/bottom-icon-5.restore20261204b.svg`。
- **资金页弹窗修复**：`js/chunk-413f3e99.fundfix20261204c.js`、`js/chunk-6f3cd7dd.fundfix20261204d.js`。
- **注册流程跳过实名认证（KYC）**：`wap/index.html`、`wap/js/setFond.kycskip20261204a.js`。
- **实名认证入口隐藏、资金页提示文案调整、历史仓位紧凑样式、交割详情弹窗按钮修复（对称等宽）、交割合约最小金额提示隐藏、聊天草稿/输入中状态同步**：`wap/index.html`、`index.html`（内联样式/脚本注入方式实现，未改动业务 chunk）。
- **行情列表排序、历史仓位纯文本样式、弹窗按钮** 等前端调整已在 `wap/index.html` / Java 接口中体现。

## 三、后台在线客服增强（admin）

- **已读回执 / 引用回复 / 撤回（含已读撤回）/ 复制按钮**：
  - `source/comm/OnlineChat/src/project/onlinechat/OnlineChatMessage.java`
  - `source/comm/OnlineChat/src/project/onlinechat/OnlineChatMessageService.java`
  - `source/comm/OnlineChat/src/project/onlinechat/internal/OnlineChatMessageServiceImpl.java`
  - `source/comm/OnlineChat/src/project/onlinechat/OnlineChatVisitorMessageService.java`
  - `source/comm/OnlineChat/src/project/onlinechat/internal/OnlineChatVisitorMessageServiceImpl.java`
  - `source/comm/OnlineChat/src/project/web/admin/NewAdminOnlineChatController.java`
  - `source/admin/src/main/webapp/online_chat_new.jsp`
- **快捷回复中英对照、逐条消息自动翻译（↻）、输入中/草稿同步**：同上 JSP + 服务端接口。
- **多语言翻译升级**：`NewOnlineChatController`、`online_chat_new.jsp`（翻译接口走 realtime 服务）。
- **取消 AI 自动回复；仅客户首次进入会话页自动发送一条问候语（VEXUS_SYSTEM）**：
  - `source/comm/OnlineChat/src/project/web/api/NewOnlineChatController.java`
- **会话列表所有管理员可见、发送不再受“该用户已移交”限制**。

## 四、交割合约

- **取消下单最低金额限制**（删除后端 `unit_amount` 校验）：
  - `source/comm/Futures/src/project/futures/internal/FuturesOrderServiceImpl.java`
- 前端「最少/最小金额」提示隐藏：`frontend/zcx/wap/index.html`、`frontend/zcx/index.html`。

## 五、数据库变更

- `onlinechat-message-columns.sql`：`T_ONLINECHAT_MESSAGE` 新增 `READ_STATUS`、`READ_TIME`、`QUOTE_ID`、`QUOTE_CONTENT` 字段（已读/引用/撤回功能所需）。

## 六、部署提示

1. Java 类编译（javac -source 8 -target 8）后需同时覆盖 **admin / web / data** 三个 webapp 的 `WEB-INF/classes`（data 为 RMI 服务端）。
2. JSP / include 文件上传至 `admin` 应用对应路径后重启 Tomcat。
3. 前端文件覆盖到 `/www/wwwroot/vexus/site/` 对应路径（`frontend/zcx` 即该目录镜像）。
4. 变更前建议备份目标文件；本次更新涉及的部署备份位于服务器 `/root/backup/vexus-*`。
