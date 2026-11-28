# 补丁：验证码登录（login_idcode）补记最后登录 IP

> 2026-11-29 生产环境应用内补丁，涉及类：
> `project.web.api.UserController#login_idcode(HttpServletRequest)`
> 备份：`/www/backup/vexus_fix_20261129/UserController.class.before-ipfix`
> 和 `/www/backup/vexus_fix_20261129/web-classes-before-ipfix.tar.gz`

## 背景

`UserController.login_idcode` 登录成功时只返回 token，不更新 `PAT_PARTY.LOGIN_IP`，
因此后台用户列表里通过「邮箱验证码登录」的账号最后登录 IP 不会更新。

## 补丁逻辑（等价源码）

在 `login_idcode` 方法**成功返回前**追加：

```java
try {
    String un = request.getParameter("username");
    party.PartyService ps = (party.PartyService) kernel.web.ApplicationUtil.getBean(party.PartyService.class);
    party.model.Party p = ps.findPartyByUsername(un);
    if (p == null) p = ps.findPartyByVerifiedEmail(un);
    if (p == null) p = ps.findPartyByVerifiedPhone(un);
    if (p != null) {
        p.setLogin_ip(getIp(request));
        ps.update(p);
    }
} catch (Throwable ignore) {
    // 补记 IP 失败不影响登录
}
```

> 注意：最终更新的字段由 `PartyService.update` 动态拼接，只更新非空字段，不会覆盖
> `LAST_LOGIN_TIME`（另由数据库 `trg_party_bu_keep_login_time` 触发器保护）。

## 生产环境部署方式（无源码、无重新构建条件时的字节码补丁）

使用 javassist 对已部署的 `UserController.class` 的 `login_idcode` 方法执行 `insertAfter`，
注入上述逻辑（`ApplicationUtil.getBean(PartyService.class)` 获取 Spring Bean，
`this.getIp(request)` 为 `BaseAction` 继承方法），然后替换 class 并重启 Tomcat：

```bash
# 备份
cp /opt/vexus/tomcat9/webapps/web/WEB-INF/classes/project/web/api/UserController.class \
   /www/backup/UserController.class.bak
# 用 javassist 生成新 class（见仓库外补丁脚本），替换后：
systemctl restart vexus-tomcat
```

## 源码重建时的合并方式

如果能重新构建 `api`/`web` WAR，请直接把上面的 try/catch 代码合并进
`UserController.login_idcode` 成功分支（返回 `ResultObject` 之前），无需字节码补丁。

## 回滚

```bash
cp /www/backup/vexus_fix_20261129/UserController.class.before-ipfix \
   /opt/vexus/tomcat9/webapps/web/WEB-INF/classes/project/web/api/UserController.class
chown www:www /opt/vexus/tomcat9/webapps/web/WEB-INF/classes/project/web/api/UserController.class
systemctl restart vexus-tomcat
```
