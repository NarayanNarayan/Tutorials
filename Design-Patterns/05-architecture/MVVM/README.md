# MVVM Pattern

## Intent

View binds to ViewModel properties; ViewModel exposes Model state for UI.

## Problem / Solution

**Problem:** Manual UI updates are error-prone and verbose.

**Solution:** ViewModel with observable properties; View auto-syncs via bindings.

## Structure

```mermaid
classDiagram
    class Client
    class MVVM
    Client --> MVVM
```

## When to Use

WPF, SwiftUI, Angular, Vue reactive bindings.

## When Not to Use

Simple static pages without dynamic state.

## Relation to GoF

Observer/Publish-Subscribe between ViewModel and View.

## Trade-offs

Binding debugging; ViewModel bloat; two-way binding pitfalls.

## In the Wild

- **WPF / Avalonia**: XAML data binding
- **Vue.js**: Reactive ViewModel-like components
- **Android Jetpack**: `ViewModel` + LiveData

## Run Examples

```bash
# Java
javac MVVM.java && java MVVM

# JavaScript
node MVVM.js

# TypeScript
npx tsx MVVM.ts

# C++
g++ -std=c++17 -o demo MVVM.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/MVVM/MVVM.cs

# Go
go run MVVM.go

# Python
python3 MVVM.py
```

## Language Comparison

MVVM shines with declarative UI; MVP better for imperative toolkits.
