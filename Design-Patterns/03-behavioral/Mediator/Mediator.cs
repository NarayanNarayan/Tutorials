/*
 * Mediator Pattern (behavioral)
 * Theme: Notifications and orders
 * Coordinate order status updates between services.
 */
sealed class OrderMediator {
    public void Notify(string sender, string @event){
        if (sender == "Payment" && @event == "confirmed") Console.WriteLine("Notify Warehouse to pack");
        if (sender == "Warehouse" && @event == "packed") Console.WriteLine("Notify Customer via Email");
    }
}
sealed class PaymentService(OrderMediator m) { public void Confirm(){ Console.WriteLine("Payment confirmed"); m.Notify("Payment", "confirmed"); } }
sealed class WarehouseService(OrderMediator m) { public void Packed(){ Console.WriteLine("Warehouse packed order"); m.Notify("Warehouse", "packed"); } }
Console.WriteLine("=== Mediator Demo ===");
var mediator = new OrderMediator(); new PaymentService(mediator).Confirm(); new WarehouseService(mediator).Packed();
Console.WriteLine("=== Done ===");
