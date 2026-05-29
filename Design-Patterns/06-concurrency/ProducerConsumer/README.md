# Producer Consumer Pattern

## Intent

Decouple data production from consumption via a shared buffer.

## Problem / Solution

**Problem:** Producers and consumers operate at different rates.

**Solution:** Bounded queue; producers enqueue; consumers dequeue; backpressure when full.

## Structure

```mermaid
classDiagram
    class Client
    class ProducerConsumer
    Client --> ProducerConsumer
```

## When to Use

Task queues, log processing, image pipelines.

## When Not to Use

Synchronous request/response with immediate response required.

## Relation to GoF

Guarded Suspension on buffer; Observer for work availability.

## Trade-offs

Queue sizing; poison messages; ordering guarantees.

## In the Wild

- **Java**: `BlockingQueue`
- **Go**: Channels (`chan T`)
- **Python**: `queue.Queue`
- **RabbitMQ**: Brokered producer-consumer

## Run Examples

```bash
# Java
javac ProducerConsumer.java && java ProducerConsumer

# JavaScript
node ProducerConsumer.js

# TypeScript
npx tsx ProducerConsumer.ts

# C++
g++ -std=c++17 -o demo ProducerConsumer.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=06-concurrency/ProducerConsumer/ProducerConsumer.cs

# Go
go run ProducerConsumer.go

# Python
python3 ProducerConsumer.py
```

## Language Comparison

Go channels idiomatically implement this; Java uses BlockingQueue.
