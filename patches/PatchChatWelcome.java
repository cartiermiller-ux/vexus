import javassist.*;
import javassist.expr.*;

/**
 * 2026-12-01 修复 web 端在线客服发送 500（NoSuchMethodError: NewOnlineChatController$1.<init>）
 *
 * 原因：11-26 的「聊天欢迎语」补丁只部署了 NewOnlineChatController.class，
 * 没有部署配套的 NewOnlineChatController$1.class（编译输出在
 * /root/vexus-deploy/patch-chat-welcome/ 下但 deploy_chat_welcome.sh 漏拷）。
 * 旧 $1.class 的构造器是 (outer, String, String, String)，新 outer 调用的是
 * (outer, String, String) → 首次发消息 NoSuchMethodError → 500 → 前端一直转圈。
 *
 * 本补丁：把 sendWelcomeOnce 改成同步发送固定欢迎语（不再 new $1），
 * 保留"每个用户只发一次"的 GREETED 去重逻辑；欢迎语内容与源码一致。
 */
public class PatchChatWelcome {
    public static void main(String[] args) throws Exception {
        ClassPool pool = ClassPool.getDefault();
        pool.insertClassPath("/opt/vexus/tomcat9/webapps/web/WEB-INF/classes");
        insertJars(pool, new java.io.File("/opt/vexus/tomcat9/lib"));
        insertJars(pool, new java.io.File("/opt/vexus/tomcat9/webapps/web/WEB-INF/lib"));

        CtClass cc = pool.get("project.web.api.NewOnlineChatController");
        CtMethod m = cc.getDeclaredMethod("sendWelcomeOnce", new CtClass[]{pool.get("java.lang.String"), pool.get("java.lang.String")});
        m.setBody(
            "{" +
            "  String key = ($2 != null) ? (\"ip:\" + $2) : (\"party:\" + $1);" +
            "  if (!GREETED.add(key)) { return; }" +
            "  String welcome = \"您好，我是 Vexus 在线客服助手。请问有什么可以帮您？您可以咨询注册、KYC、充值提现、现货/合约交易、手续费或账户安全等问题。\";" +
            "  try {" +
            "    if ($2 != null) {" +
            "      $0.onlineChatVisitorMessageService.saveSend($2, \"text\", \"receive\", welcome, \"AI_SYSTEM\");" +
            "    } else {" +
            "      $0.onlineChatMessageService.saveSend($1, \"text\", \"receive\", welcome, \"AI_SYSTEM\");" +
            "    }" +
            "  } catch (java.lang.Throwable ignored) {}" +
            "}"
        );

        java.io.File out = new java.io.File("/tmp/chwelcome/out");
        out.mkdirs();
        cc.writeFile(out.getAbsolutePath());
        System.out.println("PATCHED " + cc.getName() + " -> " + out.getAbsolutePath());
    }

    private static void insertJars(ClassPool pool, java.io.File dir) {
        java.io.File[] jars = dir == null ? null : dir.listFiles();
        if (jars == null) return;
        for (java.io.File f : jars) {
            if (f.getName().endsWith(".jar")) {
                try { pool.insertClassPath(f.getAbsolutePath()); } catch (Throwable ignore) {}
            }
        }
    }
}
