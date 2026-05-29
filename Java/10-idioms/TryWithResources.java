/*
 * Java Idiom: Try-With-Resources
 * Auto-close AutoCloseable resources at end of try block.
 */

import java.io.IOException;
import java.io.StringReader;

class LineReader implements AutoCloseable {
    private final StringReader reader;

    LineReader(String data) {
        this.reader = new StringReader(data);
        System.out.println("[resource] opened");
    }

    int read(char[] buffer) throws IOException {
        return reader.read(buffer);
    }

    public void close() {
        System.out.println("[resource] closed");
    }
}

public class TryWithResources {
    public static void main(String[] args) throws IOException {
        System.out.println("=== Try-With-Resources Demo ===");
        try (LineReader in = new LineReader("Design Patterns")) {
            char[] buf = new char[32];
            int n = in.read(buf);
            System.out.println("Read: " + new String(buf, 0, n));
        }
        System.out.println("=== Done ===");
    }
}
