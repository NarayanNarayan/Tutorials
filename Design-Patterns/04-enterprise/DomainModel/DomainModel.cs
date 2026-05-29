/*
 * DomainModel Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Use rich domain objects combining data and behavior reflecting business rules.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class Line { public double Price; public int Qty; public Line(double p,int q){Price=p;Qty=q;} }
class Order { public int Id; public List<Line> Lines;
    public double CalculateTotal(){ var sub=Lines.Sum(l=>l.Price*l.Qty); var total=sub*1.08;
        Console.WriteLine($"[DomainModel] order {Id} total={total:F2}"); return total; } }
static void Run(){ new Order{Id=7,Lines=new(){new Line(10,2),new Line(5,1)}}.CalculateTotal(); }
Console.WriteLine("=== DomainModel Demo ===");
Run();
Console.WriteLine("=== Done ===");
