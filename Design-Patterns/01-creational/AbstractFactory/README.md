# Abstract Factory Pattern

## Intent

Provide an interface for creating families of related objects without specifying concrete classes.

## Problem / Solution

**Problem:** UI themes or DB drivers need coordinated product families.

**Solution:** Abstract factory interface with methods per product; concrete factories return matching sets.

## Structure

```mermaid
classDiagram
    class Client
    class AbstractFactory
    Client --> AbstractFactory
```

## When to Use

Themed UI kits, cross-platform widget sets, JDBC driver families.

## When Not to Use

Products are unrelated or only one family is needed.

## In the Wild

- **Java**: JDBC `Connection`, `Statement`, `ResultSet` from one driver
- **.NET**: `DbProviderFactory` → connection + command family
- **Qt**: Widget style factories for platform themes

## Run Examples

```bash
# Java
javac AbstractFactory.java && java AbstractFactory

# JavaScript
node AbstractFactory.js

# TypeScript
npx tsx AbstractFactory.ts

# C++
g++ -std=c++17 -o demo AbstractFactory.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=01-creational/AbstractFactory/AbstractFactory.cs

# Go
go run AbstractFactory.go

# Python
python3 AbstractFactory.py
```

## Language Comparison

Abstract Factory is Factory Method applied to product families.
