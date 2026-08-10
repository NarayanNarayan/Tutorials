/*
 * Deliberately flawed Java, used as the tutorial's second analysis target.
 * Section 14 imports this to show that the same CPGQL queries work across
 * languages — only the frontend changes.
 *
 * This code exists to be analysed. Do not deploy it.
 */

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.PreparedStatement;
import java.io.IOException;

public class Service {

    private Connection conn;

    /* --- 1. SQL injection: user input concatenated into a query ---------- */
    public ResultSet findUser(String username) throws Exception {
        Statement stmt = conn.createStatement();
        String query = "SELECT * FROM users WHERE name = '" + username + "'";
        return stmt.executeQuery(query);
    }

    /* --- 2. The parameterised counterpart, for contrast ------------------ */
    public ResultSet findUserSafe(String username) throws Exception {
        PreparedStatement stmt =
            conn.prepareStatement("SELECT * FROM users WHERE name = ?");
        stmt.setString(1, username);
        return stmt.executeQuery();
    }

    /* --- 3. Command injection: input reaches Runtime.exec ---------------- */
    public void backup(String target) throws IOException {
        Runtime.getRuntime().exec("tar czf backup.tgz " + target);
    }

    /* --- 4. Path traversal: unvalidated path used to open a file -------- */
    public String readFile(String name) throws IOException {
        java.io.File f = new java.io.File("/var/data/" + name);
        java.util.Scanner s = new java.util.Scanner(f);
        StringBuilder sb = new StringBuilder();
        while (s.hasNextLine()) {
            sb.append(s.nextLine());
        }
        s.close();
        return sb.toString();
    }

    /* --- 5. Entry point: where tainted data enters ---------------------- */
    public void handle(String[] args) throws Exception {
        if (args.length > 0) {
            findUser(args[0]);
            backup(args[0]);
            readFile(args[0]);
        }
    }

    public static void main(String[] args) throws Exception {
        new Service().handle(args);
    }
}
