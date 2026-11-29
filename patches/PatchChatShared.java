import javassist.*;
import java.io.File;

/**
 * 2026-11-29 客服会话共享补丁（部署到 data webapp 的 RMI 实现类）
 *
 * 背景：后台客服会话按 MessageUser.target_username 分配给「当前在线客服」
 *（T_CUSTOMER 中 ONLINE_STATE=1 的账号，原线上只有 vexusadmin），
 * 因此新增管理员账号的会话列表和未读数都是空的。
 *
 * 补丁：重写 OnlineChatMessageServiceImpl 的
 *   - cacheGetMessageUserPage：返回全部会话（忽略 target_username 过滤）
 *   - unreadMsg：未读总数统计全部会话（忽略 target_username 过滤）
 *
 * 编译/运行（服务器上）：
 *   javac -cp /tmp/javassist.jar -d /tmp/chatpatch PatchChatShared.java
 *   java -cp /tmp/chatpatch:/tmp/javassist.jar PatchChatShared
 *   cp /tmp/chatpatch/out/project/onlinechat/internal/OnlineChatMessageServiceImpl.class \
 *      /opt/vexus/tomcat9/webapps/data/WEB-INF/classes/project/onlinechat/internal/
 *   systemctl restart vexus-tomcat
 */
public class PatchChatShared {
    public static void main(String[] args) throws Exception {
        ClassPool pool = ClassPool.getDefault();
        pool.insertClassPath("/opt/vexus/tomcat9/webapps/data/WEB-INF/classes");
        CtClass cc = pool.get("project.onlinechat.internal.OnlineChatMessageServiceImpl");

        CtMethod m1 = cc.getDeclaredMethod("cacheGetMessageUserPage");
        m1.setBody(
            "{" +
            "  java.util.List all = new java.util.ArrayList($0.cahce_user.values());" +
            "  java.util.List res = new java.util.ArrayList();" +
            "  java.util.Iterator it = all.iterator();" +
            "  while (it.hasNext()) {" +
            "    project.onlinechat.MessageUser u = (project.onlinechat.MessageUser) it.next();" +
            "    if (u.getDelete_status() == -1) continue;" +
            "    res.add(u);" +
            "  }" +
            "  java.util.Collections.sort(res);" +
            "  return res;" +
            "}"
        );

        CtMethod m2 = cc.getDeclaredMethod("unreadMsg");
        m2.setBody(
            "{" +
            "  int total = 0;" +
            "  if (kernel.util.StringUtils.isNullOrEmpty($1)) {" +
            "    java.util.Iterator it = $0.cahce_user.values().iterator();" +
            "    while (it.hasNext()) {" +
            "      project.onlinechat.MessageUser u = (project.onlinechat.MessageUser) it.next();" +
            "      if (\"user\".equals($2)) total += u.getUser_unreadmsg();" +
            "      else if (\"customer\".equals($2)) total += u.getCustomer_unreadmsg();" +
            "    }" +
            "    return total;" +
            "  }" +
            "  project.onlinechat.MessageUser u = (project.onlinechat.MessageUser) $0.cahce_user.get($1);" +
            "  if (u == null) return 0;" +
            "  if (\"user\".equals($2)) return u.getUser_unreadmsg();" +
            "  if (\"customer\".equals($2)) return u.getCustomer_unreadmsg();" +
            "  return 0;" +
            "}"
        );

        cc.writeFile("/tmp/chatpatch/out");
        System.out.println("patched: " + cc.getName());
    }
}