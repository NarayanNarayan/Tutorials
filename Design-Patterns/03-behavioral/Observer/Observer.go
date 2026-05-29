/*
 * Observer Pattern (behavioral)
 * Theme: Notifications and orders
 * Publish order events to multiple notification subscribers.
 */
package main
import "fmt"
type Subscriber interface{ Update(event string) }
type EmailSubscriber struct{}; func (EmailSubscriber) Update(event string){ fmt.Println("Email =>", event) }
type SmsSubscriber struct{}; func (SmsSubscriber) Update(event string){ fmt.Println("SMS =>", event) }
type OrderEvents struct{ subs []Subscriber }
func (e *OrderEvents) Subscribe(s Subscriber){ e.subs = append(e.subs, s) }
func (e OrderEvents) Publish(event string){ for _, s := range e.subs { s.Update(event) } }
func main(){ fmt.Println("=== Observer Demo ==="); events:=&OrderEvents{}; events.Subscribe(EmailSubscriber{}); events.Subscribe(SmsSubscriber{}); events.Publish("Order A-200 shipped"); fmt.Println("=== Done ===") }
