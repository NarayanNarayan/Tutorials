# Realtime Push Pattern

## Intent

Server pushes updates to clients without polling.

## Problem / Solution

**Problem:** Polling wastes bandwidth and adds latency.

**Solution:** WebSocket, SSE, or long-polling for server-initiated messages.

## Structure

```mermaid
classDiagram
    class Client
    class RealtimePush
    Client --> RealtimePush
```

## When to Use

Chat, live scores, notifications, collaborative editing.

## When Not to Use

Rare updates where polling every minute suffices.

## Relation to GoF

Observer with server as subject; Mediator via connection hub.

## Trade-offs

Connection management; scaling WebSockets; fallback transports.

## In the Wild

- **Socket.io**: WebSocket with fallbacks
- **Server-Sent Events**: One-way HTTP push
- **Firebase**: Realtime database listeners
- **SignalR**: .NET realtime hub

## Run Examples

```bash
# Java
javac RealtimePush.java && java RealtimePush

# JavaScript
node RealtimePush.js

# TypeScript
npx tsx RealtimePush.ts

# C++
g++ -std=c++17 -o demo RealtimePush.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=08-frontend/RealtimePush/RealtimePush.cs

# Go
go run RealtimePush.go

# Python
python3 RealtimePush.py
```

## Language Comparison

SSE simpler for one-way; WebSocket for bidirectional.
