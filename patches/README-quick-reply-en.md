# 在线客服「快捷回复」点击自动翻译成英文

- 日期：2026-12-01
- 服务器：38.14.197.87（Vexus 生产，Tomcat 9 / `/opt/vexus/tomcat9`）
- 文件：`/opt/vexus/tomcat9/webapps/admin/online_chat_new.jsp`
  - 该页被 `include/top.jsp` 静态引用，`top.jsp` 又被登录后的主页面 `auto_monitor_iframe.jsp`
    （`normal/LoginSuccessAction!view.action` 的视图）引用，因此它属于后台主页面的一部分。
  - 修改只涉及文件末尾内联 `<script>`（快捷回复渲染逻辑），未改 JSP 标签/Java 代码。

## 行为

点击后台在线客服输入框上方的快捷回复按钮：

1. 按钮显示「翻译中...」；
2. 调用站点统一的翻译服务 `POST /realtime/translate`（`{target:'en', texts:[原文]}`）；
3. 把英文译文填入 `#send-textarea`（不再填中文原文），坐席确认后点「发送」发给客户；
4. 翻译结果写入浏览器 `localStorage`（`vexus_quick_reply_en_cache`），再次点击秒回；
5. 翻译失败时回填中文原文并提示「自动翻译失败，已填入原文」；
6. **Shift + 点击** = 填入中文原文（仍可给中文客户用）。

服务端 `/realtime/translate`（127.0.0.1:5006，`/root/vexus-deploy/realtime_service.py`）本身无改动；
已预热默认 5 条快捷语的中译英缓存。

## 部署与回滚

历史备份：`/opt/vexus/tomcat9/webapps/admin/online_chat_new.jsp.bak-quickreply-en-20261201_155948`

回滚：

```bash
cp -a /opt/vexus/tomcat9/webapps/admin/online_chat_new.jsp.bak-quickreply-en-20261201_155948 \
      /opt/vexus/tomcat9/webapps/admin/online_chat_new.jsp
chown www:www /opt/vexus/tomcat9/webapps/admin/online_chat_new.jsp
# 后台 Ctrl+F5 强刷即可（JSP 重新编译）
```

## 验证

- 无头 Chrome（Puppeteer）用同源测试页加载同一段 JS，实测：
  - 点击快捷语 1 → `Hello, how can I help you?`（首次冷启动约 3.5s，服务端预热后 <1s）
  - 点击快捷语 2 → `Please wait, I'm checking for you.`（443ms）
  - 再次点击 → 31ms（前端 localStorage 缓存）
  - Shift+点击 → 原文中文（35ms）
- 服务器端 `curl /realtime/translate` 返回 200/正确英文；Tomcat 无 JSP 编译错误。
- 仓库内本文件为修改后完整 JSP，可直接对比。
