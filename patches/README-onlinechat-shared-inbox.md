# 补丁：后台客服会话共享（2026-11-29）

## 现象

后台「客服会话」只有 `vexusadmin` 能看到会话和未读消息，新增的管理员账号
（`vexusadmin2`、`vexusadmin3`）列表为空、收不到新消息。

## 原因

- 客服会话按 `MessageUser.target_username` **分配给当前在线客服**：
  `T_CUSTOMER` 表中只有 `vexusadmin` 一条记录且 `ONLINE_STATE=1`，
  新管理员没有 `T_CUSTOMER` 记录，游客消息全部 target 到 `vexusadmin`；
- 会话列表 `cacheGetMessageUserPage` 和未读数 `unreadMsg` 都按
  `target_username == 当前登录账号` 过滤，所以新管理员始终是空。

## 修复方式

客服服务的实现在 **data webapp**（RMI 服务端），admin 里只是 RMI 代理。
因此修改 `data` 的：

`/opt/vexus/tomcat9/webapps/data/WEB-INF/classes/project/onlinechat/internal/OnlineChatMessageServiceImpl.class`

- `cacheGetMessageUserPage`：返回所有会话，不再按 target 过滤；
- `unreadMsg`：未读总数统计所有会话，不再按 target 过滤。

补丁源码：`patches/PatchChatShared.java`（javassist 生成替换 class）。

## 部署与验证

1. 备份原 class：
   `/www/backup/vexus_fix_20261129/OnlineChatMessageServiceImpl.data.class.before-shared-inbox`
2. 用 `PatchChatShared` 生成并替换 data webapp 中的 class；
3. `systemctl restart vexus-tomcat`（启动约 7 分钟）；
4. 验证：三个管理员登录后 `userlist` 均返回相同会话列表（实测 50 个会话、未读 17），
   站点/API/后台均 200。

## 回滚

```bash
cp /www/backup/vexus_fix_20261129/OnlineChatMessageServiceImpl.data.class.before-shared-inbox \
   /opt/vexus/tomcat9/webapps/data/WEB-INF/classes/project/onlinechat/internal/OnlineChatMessageServiceImpl.class
chown www:www /opt/vexus/tomcat9/webapps/data/WEB-INF/classes/project/onlinechat/internal/OnlineChatMessageServiceImpl.class
systemctl restart vexus-tomcat
```

> 注：如果将来需要恢复「按客服分配」的模式，可先给每个客服账号在 `T_CUSTOMER`
> 建记录并维护在线状态，再回滚此补丁。