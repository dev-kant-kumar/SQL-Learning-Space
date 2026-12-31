# 16 — Practice before opening the answers

[Course index](README.md) · [Answers](17-answers.md)

Use the original seed. Every question is independent. Run `SET search_path TO learn_sql, public;` in your connection. For each answer, record the desired row grain and predict at least one result before execution.

## Fundamentals: chapters 03–04

1. Return names and cities for customers in Delhi, ordered by customer ID.
2. Return in-stock products priced from 100 through 800 inclusive, ordered by descending price then ID.
3. Find customers whose city is missing.
4. Find all February 2026 orders, using UTC boundaries that include the whole month.
5. Show each product's name and price after 18% tax, rounded to two decimals.
6. Label products `out of stock`, `low stock` (1–15), or `available` (>15).

## Aggregation: chapter 05

7. Count all customers, customers with known cities, and distinct known cities.
8. Return categories with at least two products and their average prices.
9. Count completed, pending, and cancelled orders in one result row.

## Joins: chapter 06

10. Show every customer's order count, including customers with zero orders.
11. Show every customer's completed revenue, including zero. Use purchase prices, not current catalog prices.
12. Find products that have never appeared on any order, including pending/cancelled orders in the test for appearance.

## Writes and design: chapter 07

13. Upsert Asha's city by her email and return the resulting row. Roll it back.
14. In a transaction, create a temporary `book_authors_practice` table containing order-independent author/book IDs, a composite primary key, and a positive contribution percentage capped at 100. Demonstrate a valid insert, then roll back. For this exercise the IDs are standalone; explain what referenced parent tables and foreign keys a real design needs.

## Query composition: chapter 08

15. Find customers with no completed orders using NOT EXISTS. Notice this differs from “no orders.”
16. Use a CTE to find completed orders totaling more than 1000.
17. Return every employee under Nisha, including Nisha, with depth. Ensure your recursion has a cycle guard.

## Windows: chapter 09

18. Return the latest order per customer who has placed an order, using ROW_NUMBER with deterministic ordering.
19. Return employees with the second-highest **distinct** salary. Keep all ties.
20. Return completed order totals and cumulative completed revenue in chronological order.

## Correctness and performance: chapters 11–13

21. Write a stock decrement of 3 for product 3 that succeeds only when sufficient stock exists. Return remaining stock and roll back. What does zero returned rows mean?
22. Propose an index for one customer's latest orders and show the EXPLAIN query you would use. Why might the seed still produce a sequential scan?
23. Find products whose JSONB metadata says `wireless: true`.

## Reporting challenge

24. Return monthly completed revenue for January, February, and March 2026 with UTC month boundaries, in chronological order. Extension: include months with zero revenue using generate_series and a LEFT JOIN.
25. Find the highest-revenue category using completed orders. Keep tied winners.
26. Return every customer with their latest order ID (or NULL) **and** completed revenue (or zero), one row per customer. Avoid multiplying line items by other orders.

## Explain aloud

- Why is a LEFT JOIN followed by WHERE on its right table often a hidden inner join?
- Why can SUM(DISTINCT amount) corrupt a report?
- Why does a retry need to restart the whole serializable transaction?
- Why are LIMIT without ORDER BY and latest-row queries without tie-breakers unreliable?
- Which rules belong in constraints, and which require application/transaction design?
- When should data remain relational rather than move into JSONB?

You are ready for the project when you can solve the reporting challenge and explain these answers without relying on copied SQL.
