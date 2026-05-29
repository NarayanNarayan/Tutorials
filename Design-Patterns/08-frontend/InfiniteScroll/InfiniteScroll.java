/*
 * InfiniteScroll Pattern (08-frontend)
 * Theme: UI state and data flow
 * Load content incrementally as user scrolls near the end of a list.
 */
public class InfiniteScroll {
static class PaginatedLoader {
        int page=0, pageSize=5; int[] data={1,2,3,4,5,6,7,8,9,10};
        void loadMore(){ page++; System.out.println("[Scroll] loaded page "+page); }
    }
    static void run(){ PaginatedLoader l=new PaginatedLoader(); l.loadMore(); l.loadMore(); }
    public static void main(String[] args) {
        System.out.println("=== InfiniteScroll Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
