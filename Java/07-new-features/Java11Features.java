import java.net.http.*;
import java.net.URI;
import java.nio.file.Files;
import java.nio.file.Path;

/**
 * Demonstrates Java 11 Features
 * 
 * Major features:
 * - String new methods (isBlank, lines, strip, repeat)
 * - HTTP Client (standard library)
 * - Files new methods (readString, writeString)
 * - var in lambda parameters
 */
public class Java11Features {
    
    public static void main(String[] args) {
        System.out.println("=== Java 11 Features ===\n");
        
        demonstrateStringMethods();
        demonstrateFilesMethods();
        demonstrateVarInLambda();
    }
    
    private static void demonstrateStringMethods() {
        System.out.println("--- String New Methods ---");
        
        // isBlank() - checks if empty or only whitespace
        String blank = "   ";
        System.out.println("Is blank: " + blank.isBlank());
        System.out.println("Is empty: " + blank.isEmpty());
        
        // lines() - returns stream of lines
        String multiLine = "Line 1\nLine 2\nLine 3";
        long lineCount = multiLine.lines().count();
        System.out.println("Line count: " + lineCount);
        
        // strip() - removes leading/trailing whitespace (better than trim)
        String withUnicode = "\u2000Hello\u2000";
        System.out.println("Strip: '" + withUnicode.strip() + "'");
        System.out.println("Trim: '" + withUnicode.trim() + "'");
        
        // stripLeading() and stripTrailing()
        String text = "  Hello  ";
        System.out.println("Strip leading: '" + text.stripLeading() + "'");
        System.out.println("Strip trailing: '" + text.stripTrailing() + "'");
        
        // repeat()
        String repeated = "Hello ".repeat(3);
        System.out.println("Repeat: " + repeated);
        
        System.out.println();
    }
    
    private static void demonstrateFilesMethods() {
        System.out.println("--- Files New Methods ---");
        
        try {
            // Create temp file
            Path tempFile = Files.createTempFile("test", ".txt");
            
            // writeString() - write string to file
            Files.writeString(tempFile, "Hello from Java 11");
            System.out.println("Written to file");
            
            // readString() - read entire file as string
            String content = Files.readString(tempFile);
            System.out.println("Read from file: " + content);
            
            // Clean up
            Files.delete(tempFile);
        } catch (Exception e) {
            System.out.println("Error: " + e.getMessage());
        }
        
        System.out.println();
    }
    
    private static void demonstrateVarInLambda() {
        System.out.println("--- var in Lambda Parameters (Java 11) ---");
        
        // Before Java 11: explicit types or inferred
        java.util.function.Function<String, Integer> before = (String s) -> s.length();
        
        // Java 11: can use var
        java.util.function.Function<String, Integer> withVar = (var s) -> s.length();
        
        System.out.println("Length with var: " + withVar.apply("Hello"));
        
        // Useful for annotations
        java.util.function.Function<String, String> withAnnotation = 
            (@Deprecated var s) -> s.toUpperCase();
        
        System.out.println();
    }
}

/**
 * Note: HTTP Client example would require actual HTTP server
 * Basic usage:
 * 
 * HttpClient client = HttpClient.newHttpClient();
 * HttpRequest request = HttpRequest.newBuilder()
 *     .uri(URI.create("https://example.com"))
 *     .build();
 * HttpResponse<String> response = client.send(request, 
 *     HttpResponse.BodyHandlers.ofString());
 * System.out.println(response.body());
 */

