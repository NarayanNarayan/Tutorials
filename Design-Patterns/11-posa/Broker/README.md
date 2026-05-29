# Broker Pattern

## Intent

Decouple clients and servers by routing requests through an intermediary.

## Problem / Solution

**Problem:** Direct client-server coupling complicates location, scaling, and security.

**Solution:** Broker registers services; clients send requests; broker forwards and returns.

## Structure

```mermaid
classDiagram
    class Client
    class Broker
    Client --> Broker
```

## When to Use

RPC systems, CORBA, message brokers, service discovery.

## When Not to Use

Direct HTTP REST with known URLs.

## Relation to GoF

Mediator; Proxy for remote objects.

## Trade-offs

Broker as SPOF; latency hop; broker scaling.

## In the Wild

- **gRPC**: With service mesh broker
- **RabbitMQ**: Message broker
- **CORBA ORB**: Classic broker
- **ZeroMQ**: Brokerless vs brokered modes

## Run Examples

```bash
# Java
javac Broker.java && java Broker

# JavaScript
node Broker.js

# TypeScript
npx tsx Broker.ts

# C++
g++ -std=c++17 -o demo Broker.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=11-posa/Broker/Broker.cs

# Go
go run Broker.go

# Python
python3 Broker.py
```

## Language Comparison

Message broker (async) vs RPC broker (sync request-response).
