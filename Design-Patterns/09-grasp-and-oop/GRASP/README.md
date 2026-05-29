# GRASP Pattern

## Intent

General Responsibility Assignment Software Patterns — guidelines for assigning OOP responsibilities.

## Problem / Solution

**Problem:** Novices assign methods to wrong classes causing coupling and duplication.

**Solution:** Apply patterns like Information Expert, Creator, Controller, Low Coupling.

## Structure

```mermaid
classDiagram
    class Client
    class GRASP
    Client --> GRASP
```

## When to Use

OOP design education, code reviews, initial class diagrams.

## When Not to Use

Functional programming where GRASP class rules do not apply directly.

## Relation to GoF

Precursor/complement to GoF; Controller relates to Front Controller.

## Trade-offs

Guidelines not rigid rules; context matters.

## In the Wild

- **UML design**: Responsibility assignment in diagrams
- **Clean Code**: SRP overlaps with Information Expert

## Run Examples

```bash
# Java
javac GRASP.java && java GRASP

# JavaScript
node GRASP.js

# TypeScript
npx tsx GRASP.ts

# C++
g++ -std=c++17 -o demo GRASP.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=09-grasp-and-oop/GRASP/GRASP.cs

# Go
go run GRASP.go

# Python
python3 GRASP.py
```

## Language Comparison

GRASP is pedagogical; GoF is structural/behavioral catalog.
