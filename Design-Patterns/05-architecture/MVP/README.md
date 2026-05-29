# MVP Pattern

## Intent

View is passive; Presenter handles all UI logic and updates the View.

## Problem / Solution

**Problem:** MVC controllers become bloated and hard to test.

**Solution:** Presenter mediates; View implements passive interface; easy to mock.

## Structure

```mermaid
classDiagram
    class Client
    class MVP
    Client --> MVP
```

## When to Use

WinForms, early Android, testable UI logic.

## When Not to Use

Declarative data-binding UIs (prefer MVVM).

## Relation to GoF

Similar to Facade between View and Model.

## Trade-offs

Presenter proliferation; manual view updates.

## In the Wild

- **GWT**: MVP architecture
- **Android (legacy)**: Activities as views + presenters
- **WinForms MVP**: Passive view pattern

## Run Examples

```bash
# Java
javac MVP.java && java MVP

# JavaScript
node MVP.js

# TypeScript
npx tsx MVP.ts

# C++
g++ -std=c++17 -o demo MVP.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/MVP/MVP.cs

# Go
go run MVP.go

# Python
python3 MVP.py
```

## Language Comparison

MVP = testable; MVVM = data binding reduces boilerplate.
