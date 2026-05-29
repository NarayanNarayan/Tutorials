/*
 * TemplateMethod Pattern (behavioral)
 * Theme: Notifications and orders
 * Define fixed notification flow with customizable steps.
 */
package main
import "fmt"
type NotificationPipeline struct{ Deliver func(text string) }
func (p NotificationPipeline) Send(user, text string){ fmt.Println("Prepare payload for", user); p.Deliver(text); fmt.Println("Audit log for", user) }
func main(){ fmt.Println("=== Template Method Demo ==="); NotificationPipeline{Deliver: func(text string){ fmt.Println("Email =>", text) }}.Send("alice","Order delivered"); NotificationPipeline{Deliver: func(text string){ fmt.Println("SMS =>", text) }}.Send("bob","Order delayed"); fmt.Println("=== Done ===") }
