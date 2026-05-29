# Reactor Pattern

## Intent

Demultiplex events synchronously and dispatch to handlers (reactive event loop).

## Problem / Solution

**Problem:** One thread per connection does not scale.

**Solution:** Reactor thread waits on select/epoll; dispatches ready handles to handlers.

## Structure

```mermaid
classDiagram
    class Client
    class Reactor
    Client --> Reactor
```

## When to Use

High-concurrency servers, Node.js event loop, Nginx.

## When Not to Use

CPU-bound work on reactor thread blocks all clients.

## Relation to GoF

Observer for readiness events; Mediator demux.

## Trade-offs

Blocking handlers stall loop; need thread pool for heavy work.

## In the Wild

- **Node.js**: libuv reactor event loop
- **Netty**: Java NIO reactor
- **Nginx**: Event-driven web server
- **Redis**: Single-threaded reactor

## Run Examples

```bash
# Java
javac Reactor.java && java Reactor

# JavaScript
node Reactor.js

# TypeScript
npx tsx Reactor.ts

# C++
g++ -std=c++17 -o demo Reactor.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=11-posa/Reactor/Reactor.cs

# Go
go run Reactor.go

# Python
python3 Reactor.py
```

## Language Comparison

Reactor = sync dispatch; Proactor = async completion.
