# Architecture

The application follows a modular Rails architecture.

## Principles

- Separation of concerns
- Thin controllers
- Business logic in services
- Authorization via policies
- Query isolation

---

# Backend Structure

## Controllers

Responsible only for:

- request validation
- rendering responses
- calling services

---

## Services

Contain business logic.

Examples:

- BorrowBookService
- ReturnBookService

---

## Policies

Contain authorization rules.

Examples:

- BookPolicy
- BorrowingPolicy

---

## Queries

Contain reusable query logic.

Examples:

- BooksSearchQuery

---

# Frontend

React frontend powered by Vite.

The frontend consumes internal Rails API endpoints.

---

# API

RESTful API conventions are used.

Examples:

GET /api/books
POST /api/books
POST /api/borrowings
PATCH /api/borrowings/:id/return
