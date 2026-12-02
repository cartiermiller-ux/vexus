import javassist.*;
import javassist.expr.*;

public class PatchSendShared {
    public static void main(String[] args) throws Exception {
        ClassPool pool = ClassPool.getDefault();
        pool.insertClassPath("/opt/vexus/tomcat9/webapps/admin/WEB-INF/classes");
        insertJars(pool, new java.io.File("/opt/vexus/tomcat9/lib"));
        insertJars(pool, new java.io.File("/opt/vexus/tomcat9/webapps/admin/WEB-INF/lib"));

        CtClass cc = pool.get("project.web.admin.NewAdminOnlineChatController");
        CtClass req = pool.get("javax.servlet.http.HttpServletRequest");
        CtMethod m = cc.getDeclaredMethod("send", new CtClass[]{req});
        System.out.println("method found: " + m.getSignature());

        final int[] hits = new int[]{0};
        m.instrument(new ExprEditor() {
            public void edit(MethodCall mc) throws CannotCompileException {
                System.out.println("CALL " + mc.getClassName() + "." + mc.getMethodName() + " at line " + mc.getLineNumber());
                if ("java.lang.String".equals(mc.getClassName()) && "equals".equals(mc.getMethodName())) {
                    hits[0]++;
                    mc.replace("{ $_ = true; }");
                    System.out.println("  -> replaced with true");
                }
            }
        });
        System.out.println("equals hits: " + hits[0]);

        java.io.File out = new java.io.File("/tmp/sendshare/out2");
        out.mkdirs();
        cc.writeFile(out.getAbsolutePath());
        System.out.println("PATCHED -> " + out.getAbsolutePath());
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
