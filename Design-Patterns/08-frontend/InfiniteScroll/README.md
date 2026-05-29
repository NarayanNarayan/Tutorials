# Infinite Scroll Pattern

## Intent

Load content incrementally as user scrolls near the end of a list.

## Problem / Solution

**Problem:** Loading all items upfront is slow and memory-heavy.

**Solution:** Intersection observer or scroll events trigger paginated fetch.

## Structure

```mermaid
classDiagram
    class Client
    class InfiniteScroll
    Client --> InfiniteScroll
```

## When to Use

Social feeds, search results, image galleries.

## When Not to Use

Small fixed lists; SEO pages needing full content upfront.

## Relation to GoF

Iterator over paginated API; Proxy for not-yet-loaded items.

## Trade-offs

Scroll position restore; duplicate fetch on fast scroll.

## In the Wild

- **react-window**: Virtualized lists
- **Intersection Observer API**: Browser-native trigger
- **TanStack Query**: `useInfiniteQuery`

## Run Examples

```bash
# Java
javac InfiniteScroll.java && java InfiniteScroll

# JavaScript
node InfiniteScroll.js

# TypeScript
npx tsx InfiniteScroll.ts

# C++
g++ -std=c++17 -o demo InfiniteScroll.cpp && ./demo

# C#
dotnet run --project ../../DesignPatterns.csproj -p:PatternFile=08-frontend/InfiniteScroll/InfiniteScroll.cs

# Go
go run InfiniteScroll.go

# Python
python3 InfiniteScroll.py
```

## Language Comparison

Virtualization (windowing) complements infinite scroll for DOM performance.
