import java.lang.instrument.*;
import java.io.*;
import java.lang.reflect.*;

/**
 * 清理客服缓存中的测试会话（agent 方式，无需重启）：
 * args = "ip1,ip2,..."，通过 web/admin webapp 的 RMI 代理调用 data 的 deleteByIp。
 */
public class CleanTestChats {
    private static final String LOG = "/tmp/sendshare/clean.log";

    public static void agentmain(String args, Instrumentation inst) {
        PrintWriter log = null;
        try {
            log = new PrintWriter(new FileWriter(LOG, true));
            log.println("--- CleanTestChats: " + args);
            String[] ips = args.split(",");

            String[] anchors = new String[]{
                "project.web.api.NewOnlineChatController",
                "project.web.admin.NewAdminOnlineChatController"
            };
            Object svc = null;
            Class<?> svcIfc = null;
            for (String anchorName : anchors) {
                Class<?> anchor = null;
                for (Class<?> c : inst.getAllLoadedClasses()) {
                    if (anchorName.equals(c.getName())) { anchor = c; break; }
                }
                if (anchor == null) { log.println("anchor not loaded: " + anchorName); continue; }
                try {
                    ClassLoader cl = anchor.getClassLoader();
                    Class<?> appUtil = Class.forName("kernel.web.ApplicationUtil", true, cl);
                    svcIfc = Class.forName("project.onlinechat.OnlineChatMessageService", true, cl);
                    Method getBean = appUtil.getMethod("getBean", Class.class);
                    svc = getBean.invoke(null, svcIfc);
                    log.println("using anchor " + anchorName + " svc=" + svc);
                    if (svc != null) break;
                } catch (Throwable t) {
                    log.println("anchor failed " + anchorName + ": " + t);
                }
            }
            if (svc == null) { log.println("NO SERVICE"); log.flush(); return; }

            Method delByIp = svcIfc.getMethod("deleteByIp", String.class);
            for (String ip : ips) {
                Object r = delByIp.invoke(svc, ip.trim());
                log.println("CLEANED " + ip + " -> " + r);
            }
            log.println("CLEAN_DONE");
            log.flush();
        } catch (Throwable t) {
            if (log != null) { t.printStackTrace(log); log.flush(); }
        } finally {
            if (log != null) log.close();
        }
    }
}
