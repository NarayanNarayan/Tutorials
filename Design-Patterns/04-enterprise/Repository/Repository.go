/*
 * Repository Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Mediate between domain and data mapping layers using a collection-like interface.
 */
package main
import "fmt"
type User struct{ ID int; Name string }
type UserRepository struct{ store map[int]User }
func (r *UserRepository) Save(u User){ r.store[u.ID]=u; fmt.Printf("[Repository] saved User(%d, %s)\n", u.ID, u.Name) }
func (r *UserRepository) Find(id int) (User, bool){ u, ok := r.store[id]; fmt.Printf("[Repository] find(%d)\n", id); return u, ok }
func main(){
    fmt.Println("=== Repository Demo ===")
    repo := &UserRepository{store: make(map[int]User)}
    repo.Save(User{1, "Ada"}); repo.Save(User{2, "Lin"})
    if u, ok := repo.Find(1); ok { fmt.Printf("Loaded: %s\n", u.Name) }
    fmt.Println("=== Done ===")
}
