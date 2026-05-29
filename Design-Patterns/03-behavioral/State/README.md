# State Pattern

## Intent

Allow object to alter behavior when internal state changes.

## Problem / Solution

**Problem:** Large conditionals on state enum in one class.

**Solution:** State objects implement transitions; context delegates to current state.

## Structure

```mermaid
classDiagram
    class Client
    class State
    Client --> State
```

## When to Use

Order workflows, TCP states, UI modes, vending machines.

## When Not to Use

Two states with trivial differences.

## In the Wild

- **React**: `useReducer` state machines
- **XState**: Explicit state machine library
- **TCP/IP**: Connection state diagram

## Run Examples

```bash
# Java
javac State.java && java State

# JavaScript
node State.js

# TypeScript
npx tsx State.ts

# C++
g++ -std=c++17 -o demo State.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=03-behavioral/State/State.cs

# Go
go run State.go

# Python
python3 State.py
```

## Language Comparison

State pattern vs Strategy: states know transitions; strategies don't.
