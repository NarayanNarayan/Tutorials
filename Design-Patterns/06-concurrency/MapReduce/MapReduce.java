/*
 * MapReduce Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Process large datasets by map (transform) and reduce (aggregate) phases.
 */
public class MapReduce {
static void run() {
        String[] words={"hello","world","hello","map","reduce","map"};
        java.util.Map<String,Integer> counts=new java.util.HashMap<>();
        System.out.println("[Map] emitted "+words.length+" pairs");
        for(String w: words) counts.merge(w,1,Integer::sum);
        System.out.println("[Reduce] "+counts);
    }
    public static void main(String[] args) {
        System.out.println("=== MapReduce Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
