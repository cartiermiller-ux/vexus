import java.lang.instrument.*;
import java.nio.file.*;
import java.io.*;

/**
 * 热替换 agent：agentmain 里用 Instrumentation.redefineClasses 替换已加载的类。
 * args: "CLASSNAME|PATH_TO_CLASS_FILE[|loaderContext]" 或 "PROBE"（只写日志，验证 attach 通路）。
 *   loaderContext 可选，如 "data"，用于同名类在多个 webapp classloader 里都存在时精确匹配。
 */
public class PatchAgent {
    private static final String LOG = "/tmp/sendshare/agent.log";

    public static void agentmain(String args, Instrumentation inst) {
        PrintWriter log = null;
        try {
            log = new PrintWriter(new FileWriter(LOG, true));
            log.println("--- agentmain called: " + args + " redefineSupported=" + inst.isRedefineClassesSupported());
            if ("PROBE".equals(args)) {
                log.println("PROBE_OK");
                log.flush();
                return;
            }
            String[] p = args.split("\\|");
            String name = p[0];
            String path = p[1];
            String ctx = p.length > 2 ? p[2] : null;
            byte[] bytes = Files.readAllBytes(Paths.get(path));
            Class<?> target = null;
            ClassLoader targetLoader = null;
            for (Class<?> c : inst.getAllLoadedClasses()) {
                if (!c.getName().equals(name)) continue;
                ClassLoader cl = c.getClassLoader();
                if (ctx != null) {
                    String s = cl == null ? "" : cl.toString();
                    if (s.indexOf("context: " + ctx) < 0) continue;
                }
                target = c;
                targetLoader = cl;
                break;
            }
            if (target == null) { log.println("NOT_LOADED " + name + " ctx=" + ctx); log.flush(); return; }
            inst.redefineClasses(new ClassDefinition(target, bytes));
            log.println("REDEFINED " + name + " loader=" + targetLoader);
            log.flush();
        } catch (Throwable t) {
            if (log != null) { t.printStackTrace(log); log.flush(); }
        } finally {
            if (log != null) log.close();
        }
    }
}
