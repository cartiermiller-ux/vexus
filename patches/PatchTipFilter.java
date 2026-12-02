import javassist.*;

/**
 * 2026-12-01 修复「后台没有提示音」
 *
 * 现象：客户发来聊天消息后，后台没有提示音/语音播报。
 *
 * 原因：聊天通知（T_TIP，model=OP_ADMIN_ONLINECHAT）按 target_username 定向到
 * 当前在线客服（T_CUSTOMER 里唯一的 vexusadmin），而实际登录的是 vexusadmin2；
 * data webapp 的 TipServiceImpl.filterTips 对 MUST_USERNAME_MODEL（仅 ONLINECHAT）
 * 强制要求 target_username == 当前登录名，所以 vexusadmin2 永远拿不到聊天通知，
 * 前端 top.jsp 的轮询 getNewTips 返回空 → 不播提示音。
 *
 * 修法：把 TipServiceImpl$1.evaluate（匿名 Predicate）改成「只按时间戳过滤」，
 * 聊天通知对所有后台管理员可见（与 11-29 的客服会话共享一致）。
 */
public class PatchTipFilter {
    public static void main(String[] args) throws Exception {
        ClassPool pool = ClassPool.getDefault();
        pool.insertClassPath("/opt/vexus/tomcat9/webapps/data/WEB-INF/classes");
        insertJars(pool, new java.io.File("/opt/vexus/tomcat9/lib"));
        insertJars(pool, new java.io.File("/opt/vexus/tomcat9/webapps/data/WEB-INF/lib"));

        CtClass cc = pool.get("project.tip.internal.TipServiceImpl$1");
        CtClass obj = pool.get("java.lang.Object");
        CtMethod m = cc.getDeclaredMethod("evaluate", new CtClass[]{obj});
        m.setBody(
            "{" +
            "  project.tip.model.Tip tip = (project.tip.model.Tip) $1;" +
            "  if ($0.val$lastTimeStamp == null) { return true; }" +
            "  return tip.getTime_stamp().longValue() > $0.val$lastTimeStamp.longValue();" +
            "}"
        );

        java.io.File out = new java.io.File("/tmp/tipfilter/out");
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
