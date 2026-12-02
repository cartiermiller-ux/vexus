import javassist.*;
import javassist.expr.*;

/**
 * 2026-12-01 鑱婂ぉ娆㈣繋璇敼涓鸿嫳鏂?+ 淇鍙戦€?500锛圢oSuchMethodError: NewOnlineChatController$1.<init>锛? *
 * 鑳屾櫙锛?1-26 鐨勩€岃亰澶╂杩庤銆嶈ˉ涓佸彧閮ㄧ讲浜?NewOnlineChatController.class锛? * 婕忛儴缃查厤濂楃殑 NewOnlineChatController$1.class锛屽鑷寸敤鎴峰彂娑堟伅 500銆? * 鏈ˉ涓佹妸 sendWelcomeOnce 鏀逛负鍚屾鍙戦€佹杩庤锛堜笉鍐?new $1锛夛紝
 * 骞舵妸娆㈣繋璇枃妗堟敼涓鸿嫳鏂囷紙闈㈠悜娴峰瀹㈡埛锛夈€? */
public class PatchChatWelcomeEn {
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
            "  String welcome = \"Hello! I am the Vexus online customer service assistant. How can I help you? You can ask about registration, KYC, deposits and withdrawals, spot/futures trading, fees, account security, and more.\";" +
            "  try {" +
            "    if ($2 != null) {" +
            "      $0.onlineChatVisitorMessageService.saveSend($2, \"text\", \"receive\", welcome, \"AI_SYSTEM\");" +
            "    } else {" +
            "      $0.onlineChatMessageService.saveSend($1, \"text\", \"receive\", welcome, \"AI_SYSTEM\");" +
            "    }" +
            "  } catch (java.lang.Throwable ignored) {}" +
            "}"
        );

        java.io.File out = new java.io.File("/tmp/chwelcomeen/out");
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

