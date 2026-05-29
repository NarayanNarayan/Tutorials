# Idempotent Consumer Pattern

## Intent

Process the same message multiple times without duplicate side effects.

## Problem / Solution

**Problem:** At-least-once delivery causes duplicate orders, payments, or emails.

**Solution:** Track processed message IDs or use natural idempotency keys.

## Structure

```mermaid
classDiagram
    class Client
    class IdempotentConsumer
    Client --> IdempotentConsumer
```

## When to Use

Message queues, webhooks, payment callbacks, outbox consumers.

## When Not to Use

Exactly-once end-to-end without dedup infrastructure.

## Relation to GoF

Memento of processed IDs; Command with idempotent execute.

## Trade-offs

Dedup store growth; TTL policies; key design.

## In the Wild

- **Stripe**: Idempotency-Key header
- **Kafka**: Idempotent producer + consumer offsets
- **AWS SQS**: Visibility timeout + dedup FIFO queues

## Run Examples

```bash
# Java
javac IdempotentConsumer.java && java IdempotentConsumer

# JavaScript
node IdempotentConsumer.js

# TypeScript
npx tsx IdempotentConsumer.ts

# C++
g++ -std=c++17 -o demo IdempotentConsumer.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=07-integration/IdempotentConsumer/IdempotentConsumer.cs

# Go
go run IdempotentConsumer.go

# Python
python3 IdempotentConsumer.py
```

## Language Comparison

Design operations to be naturally idempotent when possible (PUT by ID).
