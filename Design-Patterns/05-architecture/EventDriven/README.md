# Event Driven Pattern

## Intent

Components communicate by producing and consuming events asynchronously.

## Problem / Solution

**Problem:** Tight synchronous coupling causes cascading failures and scaling limits.

**Solution:** Event bus/broker; producers emit events; consumers react independently.

## Structure

```mermaid
classDiagram
    class Client
    class EventDriven
    Client --> EventDriven
```

## When to Use

Real-time analytics, decoupled microservices, audit trails.

## When Not to Use

Simple request/response with strong immediate consistency needs.

## Relation to GoF

Observer at scale; Mediator via event bus.

## Trade-offs

Eventual consistency, debugging distributed flows, schema evolution.

## In the Wild

- **Kafka**: Distributed event log
- **RabbitMQ**: Message broker
- **AWS EventBridge**: Cloud event bus
- **Redis Pub/Sub**: Lightweight pub/sub

## Run Examples

```bash
# Java
javac EventDriven.java && java EventDriven

# JavaScript
node EventDriven.js

# TypeScript
npx tsx EventDriven.ts

# C++
g++ -std=c++17 -o demo EventDriven.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=05-architecture/EventDriven/EventDriven.cs

# Go
go run EventDriven.go

# Python
python3 EventDriven.py
```

## Language Comparison

Event notification vs event-carried state transfer are different styles.
