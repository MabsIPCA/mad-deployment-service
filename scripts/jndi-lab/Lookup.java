import javax.naming.InitialContext;

// Test harness: performs the same JNDI lookup a vulnerable logger would perform.
public class Lookup {
    public static void main(String[] args) throws Exception {
        Object result = new InitialContext().lookup(args[0]);
        System.out.println("lookup result: " + result);
    }
}
