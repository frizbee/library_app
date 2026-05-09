# AGENTS.md

## Project Overview

This project is a full-stack Library Management System built for a Ruby on Rails technical interview exercise.

The application consists of:

- Ruby on Rails 8 backend
- React frontend using Vite
- PostgreSQL database
- RESTful API
- Authentication & Authorization
- RSpec test suite

The architecture should prioritize:

- Clean Architecture
- Separation of concerns
- Maintainability
- Idiomatic Rails patterns
- Readable and testable code

---

# Tech Stack

## Backend

- Ruby on Rails 8
- PostgreSQL
- Devise
- Pundit
- RSpec
- FactoryBot
- Faker

## Frontend

- React
- Vite
- Bun

---

# Application Requirements

## Authentication

Users can:

- Register
- Login
- Logout

Roles:

- librarian
- member

Only librarians can manage books.

---

## Books

Books contain:

- title
- author
- genre
- isbn
- total_copies

Features:

- CRUD
- Search by title, author, genre

---

## Borrowing

Members can:

- Borrow books
- Cannot borrow same book twice simultaneously

Borrowings contain:

- borrowed_at
- due_date
- returned_at

Rules:

- due_date = borrowed_at + 2 weeks
- librarian can mark books as returned

---

## Dashboards

### Librarian Dashboard

- total books
- total borrowed books
- books due today
- overdue members list

### Member Dashboard

- borrowed books
- due dates
- overdue books

---

# API Architecture

Use RESTful API conventions.

Prefer:

- thin controllers
- service objects
- query objects
- policy objects

Avoid fat controllers.

---

# Preferred Structure

```txt
app/
  controllers/
    api/
  models/
  policies/
  services/
  queries/
  serializers/
```

---

# Service Objects

Preferred services:

- BorrowBookService
- ReturnBookService

---

# Query Objects

Preferred query objects:

- BooksSearchQuery

---

# Authorization

Use Pundit policies.

Examples:

- BookPolicy
- BorrowingPolicy

---

# Testing Requirements

Use RSpec.

Required test coverage:

- models
- requests
- services
- policies

When creating or updating any controller, model, or service object:

- create a new RSpec file if one does not already exist
- update the existing RSpec file if one already exists
- ensure each public method and controller action is well tested
- cover success paths, failure paths, validation errors, authorization behavior, and important edge cases where applicable

Important edge cases:

- unavailable books
- duplicate borrowings
- overdue books
- unauthorized actions

---

# Frontend Guidelines

Frontend should:

- be responsive
- use reusable React components
- use clean state management
- avoid excessive complexity

Recommended structure:

```txt
app/javascript/
  components/
  pages/
  services/
  hooks/
  layouts/
```

---

# UI Requirements

Required pages:

- Login
- Register
- Books list
- Book details
- Borrow book flow
- Librarian dashboard
- Member dashboard

---

# Code Style

Prioritize:

- readability
- consistency
- small methods
- explicit naming
- idiomatic Rails

Avoid:

- overly clever code
- unnecessary abstractions
- premature optimization

---

# Database Rules

Use PostgreSQL.

Project convention:

- PostgreSQL port: 5431

---

# Setup Commands

## Install dependencies

```bash
bundle install
bun install
```

## Database setup

```bash
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed
```

## Run application

```bash
bin/dev
```

---

# Seed Credentials

## Librarian

email:
librarian@example.com

password:
password123

## Member

email:
member@example.com

password:
password123

---

# AI Assistant Instructions

When generating code:

- prefer Rails conventions
- prefer service objects over controller logic
- prefer Pundit for authorization
- write RSpec tests
- avoid large controllers
- avoid unnecessary gems
- prefer maintainable solutions

---

# Important Notes

This project will be reviewed during a technical interview.

The code should be:

- explainable
- maintainable
- production-like
- easy to navigate
- easy to test
