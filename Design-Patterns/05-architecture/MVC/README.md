# MVC Pattern

## Intent

Separate user interaction (Controller), presentation (View), and data (Model).

## Problem / Solution

**Problem:** Monolithic UI code mixes rendering, input handling, and business data.

**Solution:** Controller updates Model and selects View; View observes Model.

## Structure

```mermaid
classDiagram
    class Client
    class MVC
    Client --> MVC
```

## When to Use

Desktop GUIs, early web frameworks, separation of concerns.

## When Not to Use

Rich SPA where View and Controller blur (prefer MVVM/Flux).

## Relation to GoF

Observer between Model and View; Strategy for controller routing.

## Trade-offs

Massive controllers in web MVC; View-Model sync complexity.

## In the Wild

- **Spring MVC**: Controller → Model → View resolver
- **Ruby on Rails**: MVC baked into framework
- **Django**: MTV variant (Template = View)
- **ASP.NET MVC**: Controller + Razor views

## Run Examples

```bash
# Java
javac MVC.java && java MVC

# JavaScript
node MVC.js

# TypeScript
npx tsx MVC.ts

# C++
g++ -std=c++17 -o demo MVC.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/MVC/MVC.cs

# Go
go run MVC.go

# Python
python3 MVC.py
```

## Language Comparison

Server-side MVC differs from client-side component MVC (React).
