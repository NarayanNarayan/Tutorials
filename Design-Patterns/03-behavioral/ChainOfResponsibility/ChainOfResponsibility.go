/*
 * ChainOfResponsibility Pattern (behavioral)
 * Theme: Notifications and orders
 * Route order alerts across escalating notification handlers.
 */
package main
import "fmt"
type Handler interface{ SetNext(h Handler) Handler; Handle(priority int, msg string) }
type BaseHandler struct{ next Handler }
func (b *BaseHandler) SetNext(h Handler) Handler { b.next = h; return h }
type EmailHandler struct{ BaseHandler }; func (h *EmailHandler) Handle(p int, m string){ if p<=1 { fmt.Println("Email:", m); return }; if h.next != nil { h.next.Handle(p, m) } }
type SmsHandler struct{ BaseHandler }; func (h *SmsHandler) Handle(p int, m string){ if p==2 { fmt.Println("SMS:", m); return }; if h.next != nil { h.next.Handle(p, m) } }
type PagerHandler struct{ BaseHandler }; func (h *PagerHandler) Handle(_ int, m string){ fmt.Println("Pager:", m) }
func main(){ fmt.Println("=== Chain Demo ==="); root:=&EmailHandler{}; root.SetNext(&SmsHandler{}).SetNext(&PagerHandler{}); root.Handle(1,"Order shipped"); root.Handle(2,"Payment delayed"); root.Handle(3,"Warehouse outage"); fmt.Println("=== Done ===") }
