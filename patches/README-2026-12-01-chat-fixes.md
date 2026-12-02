# 2026-12-01 在线客服「发不出去消息」修复记录

用户反馈：后台客服聊天里消息一直转圈、发不出去。排查发现是两条链路同时坏了。

## 一、后台客服发送被拒（vexusadmin2 无法回复）

### 现象

- 后台在线客服（`/admin/...` 聊天面板）点发送后一直转圈；
- nginx 访问日志：`POST /admin/public/newAdminOnlineChatAction!send.action` 返回 200 但响应只有 **51 字节**；
- 库里没有新消息入库。

### 原因

51 字节 = `{"code":"1","msg":"该用户已移交","data":null}`。

`NewAdminOnlineChatController.send()` 里有校验：

```java
MessageUser messageUser = onlineChatMessageService.cacheMessageUser(partyid);
if (!loginUsername.equals(messageUser.getTarget_username())) {
    throw new BusinessException("该用户已移交");
}
```

而所有会话的 `T_MESSAGE_USER.TARGET_USERNAME` 都是 `vexusadmin`（`T_CUSTOMER` 里唯一在线的客服），
当前登录账号却是 `vexusadmin2`。11-29 的「共享收件箱」补丁只放开了**查看**
（`cacheGetMessageUserPage` / `unreadMsg`），没有放开**回复**，所以新管理员能看到会话但发不出消息。

### 修复

热更新 `admin` webapp 的 `NewAdminOnlineChatController.class`：把 `send` 方法中该
`String.equals` 的比较结果替换为 `true`（只放开发送校验，其它逻辑不变）。
与共享收件箱语义一致：任何能进入客服后台的管理员都可以回复会话。

- 补丁源码：`patches/PatchSendShared.java`（javassist `ExprEditor`）
- 热更新（不重启 Tomcat）：`Instrumentation.redefineClasses` 注入
- 已持久化到磁盘：`/opt/vexus/tomcat9/webapps/admin/WEB-INF/classes/project/web/admin/NewAdminOnlineChatController.class`
- 备份：`/www/backup/vexus_fix_20261201/NewAdminOnlineChatController.class.before-shared-send`

### 验证

用聊天 token（管理员 vexusadmin2）对一条测试会话调用 `send.action`：

```json
{"code":"0","msg":null,"data":{"send_time_stmp":null,"updatetime":"12-01 18:29","chat_id":"8d302492..."}}
```

消息以 `USERNAME=vexusadmin2` 入库（测试数据已清理）。

## 二、用户端客服发消息 500（前端一直转圈）

### 现象

- 网站上（WAP/PC）用户发客服消息时接口 500，消息发不出去：
  `GET /wap/api/newOnlinechat!send.action` → 500
- Tomcat 日志：
  `java.lang.NoSuchMethodError: project.web.api.NewOnlineChatController$1.<init>(Lproject/web/api/NewOnlineChatController;Ljava/lang/String;Ljava/lang/String;)V`
  at `NewOnlineChatController.sendWelcomeOnce(...)`

### 原因

11-26 的「聊天欢迎语」补丁（`/root/vexus-deploy/deploy_chat_welcome.sh`）重新编译了
`NewOnlineChatController`：把 send 里同步调用 DeepSeek 的 AI 回复，改成了「每个用户只发一次固定欢迎语」的异步线程，
匿名内部类变为 `NewOnlineChatController$1(outer, String, String)`。

但部署脚本**只拷了外层 class，漏拷了 `NewOnlineChatController$1.class`**，
磁盘上仍是旧版 `$1`（构造器 `(outer, String, String, String)`）。
于是第一次发消息执行 `new $1(...)` 就 `NoSuchMethodError` → 500 → 前端一直转圈。

### 修复

1. 把编译好的正确 `NewOnlineChatController$1.class`（在 `/root/vexus-deploy/patch-chat-welcome/`）
   部署到 `web/WEB-INF/classes/project/web/api/`（下次重启即为原始设计的异步版本）；
2. 热更新当前运行中的 `NewOnlineChatController.class`：`sendWelcomeOnce` 改为**同步**发送固定欢迎语
   （逻辑与源码一致，保留 `GREETED` 只发一次），不再 `new $1`，从而立即恢复发送。

- 补丁源码：`patches/PatchChatWelcome.java`（javassist `setBody`）
- 磁盘备份：`/www/backup/vexus_fix_20261201/NewOnlineChatController.web.class.before-welcome-fix`、
  `.../NewOnlineChatController$1.web.class.before-welcome-fix`

### 验证

游客身份发消息（测试 IP `203.0.113.10`）：

```
HTTP 200  {"code":"0","msg":null,"data":null}
```

库里出现两条：用户消息 + `AI_SYSTEM` 欢迎语（测试数据已清理）。

## 三、欢迎语改为英文（2026-12-01 19:12）

用户要求：默认自动回复（客户首次发来消息时自动发的欢迎语）用英文。

- 修改 `NewOnlineChatController.sendWelcomeOnce` 的欢迎语文案为：

  > Hello! I am the Vexus online customer service assistant. How can I help you? You can ask about registration, KYC, deposits and withdrawals, spot/futures trading, fees, account security, and more.

- 补丁源码：`patches/PatchChatWelcomeEn.java`（javassist 热更新 `web` context，同时落盘）
- 已保留“每个用户只发一次欢迎语”的 `GREETED` 去重逻辑，且仍不调用 AI（与 11-26 的设计一致）
- 备份：`/www/backup/vexus_fix_20261201/NewOnlineChatController.web.class.before-english`
- 验证：游客测试消息返回 200，入库的 `AI_SYSTEM` 欢迎语为上面英文（测试数据已清理）

## 四、后台提示音/通知恢复（2026-12-01 19:02）

### 现象

客户发来聊天消息后，后台没有提示音 / 语音播报。

### 原因

- 聊天通知 `T_TIP`（model=`OP_ADMIN_ONLINECHAT`）按 `target_username` 定向到当前在线客服
  （`T_CUSTOMER` 里唯一的 `vexusadmin`）；
- 实际登录的是 `vexusadmin2`；
- `data` webapp 的 `TipServiceImpl.filterTips` 对 `MUST_USERNAME_MODEL`（仅 ONLINECHAT）
  强制要求 `target_username == 当前登录名`，所以 `vexusadmin2` 的 `getNewTips` 永远返回空，
  `top.jsp` 的轮询拿不到 tip → 不播提示音。

### 修复

热更新 `data` webapp 的 `TipServiceImpl$1.evaluate`（匿名 Predicate），改为**只按时间戳过滤**：
聊天通知对所有后台管理员可见（与 11-29 的「客服会话共享」语义一致）。

- 补丁源码：`patches/PatchTipFilter.java`
- 备份：`/www/backup/vexus_fix_20261201/TipServiceImpl$1.data.class.before-shared-tips`
- 验证：用测试客户消息触发 tip 后，管理员页面的 `getNewTips` 响应从 **14 字节** 变为 **255 字节**
  （说明 tip 已送达前端，`createTip` → `voicePaly` / `playVoiceAlert`）。

> 浏览器若因自动播放限制没声音，后台右上角会出现「请点击打开消息声音提醒（开启语音播报）」按钮，
> 点一次即可（该机制在 `include/top.jsp` 中已有）。

## 五、测试会话清理（agent 方式）

测试产生的游客会话会进 `data` 内存缓存，直接删 DB 不会从后台列表消失。
`patches/CleanTestChats.java` 是一个 attach agent，可通过 `ApplicationUtil.getBean(OnlineChatMessageService.class)`
反射调用 `deleteByIp`，把测试会话从缓存里标记删除（`DELETE_STATUS=-1`），无需重启。

## 六、回滚方式

以下类都在磁盘保存了备份；回滚后重启 Tomcat 生效（`systemctl restart vexus-tomcat`，约 6-7 分钟）：

```bash
BK=/www/backup/vexus_fix_20261201
cp -a $BK/NewAdminOnlineChatController.class.before-shared-send \
      /opt/vexus/tomcat9/webapps/admin/WEB-INF/classes/project/web/admin/NewAdminOnlineChatController.class
cp -a $BK/NewOnlineChatController.web.class.before-welcome-fix \
      /opt/vexus/tomcat9/webapps/web/WEB-INF/classes/project/web/api/NewOnlineChatController.class
cp -a $BK/NewOnlineChatController\$1.web.class.before-welcome-fix \
      /opt/vexus/tomcat9/webapps/web/WEB-INF/classes/project/web/api/NewOnlineChatController\$1.class
cp -a "$BK/TipServiceImpl\$1.data.class.before-shared-tips" \
      /opt/vexus/tomcat9/webapps/data/WEB-INF/classes/project/tip/internal/TipServiceImpl\$1.class
chown www:www /opt/vexus/tomcat9/webapps/admin/WEB-INF/classes/project/web/admin/NewAdminOnlineChatController.class \
                /opt/vexus/tomcat9/webapps/web/WEB-INF/classes/project/web/api/NewOnlineChatController*.class \
                /opt/vexus/tomcat9/webapps/data/WEB-INF/classes/project/tip/internal/TipServiceImpl\$1.class
```

> 注：本次所有修复都是「热更新 class + 持久化到磁盘」，**没有重启 Tomcat**，不影响站点/API。

