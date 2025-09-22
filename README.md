# 📚 BookHaven Database Assignment

## Overview
BookHaven is a fictional bookstore that needs a **relational database** to manage its operations.  
This assignment focuses on designing and implementing a **normalized database schema** to handle:

- Books, Authors, and Publishers
- Customers and their Addresses
- Orders and Order Items
- Payments and Inventory Tracking

The goal is to reduce redundancy, ensure data integrity, and support efficient queries.

---

## 📑 Database Schema
The schema is normalized (up to **3NF**) and includes the following main tables:

- **publishers** – stores publisher details  
- **authors** – stores author information  
- **books** – book details (linked to publisher)  
- **book_authors** – many-to-many relationship between books and authors  
- **categories** & **book_categories** – book classification  
- **customers** – customer records  
- **addresses** – customer addresses (billing/shipping)  
- **orders** – transactions placed by customers  
- **order_items** – line items per order  
- **payments** – payment records linked to orders  
- **inventory_transactions** – stock movement audit  

---

## 📊 ERD (Entity Relationship Diagram)
The ERD shows the relationships between key entities.

```mermaid
erDiagram
    AUTHORS ||--o{ BOOK_AUTHORS : writes
    BOOKS ||--o{ BOOK_AUTHORS : "has"
    BOOKS }o--|| PUBLISHERS : "published by"
    BOOKS ||--o{ BOOK_CATEGORIES : categorized_as
    CATEGORIES ||--o{ BOOK_CATEGORIES : contains
    CUSTOMERS ||--o{ ADDRESSES : has
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--o{ ORDER_ITEMS : contains
    BOOKS ||--o{ ORDER_ITEMS : sold_as
    ORDERS ||--o{ PAYMENTS : paid_by
# BookHaven Database Assignment
