# Library App

A full-stack Library Management System built with:

- Ruby on Rails 8
- React
- Vite
- PostgreSQL

---

## User Story

As a library member, I want to browse and search the catalog, borrow available books, and track due dates so that I can manage my reading and avoid overdue returns.

As a librarian, I want to manage the book catalog, monitor active borrowings, identify overdue members, and mark books as returned so that library inventory stays accurate and books become available again for other members.

---

## Requirements

- Ruby 4.0.1
- PostgreSQL
- Bun
- Bundler

---

## Setup Guide

### 1. Install Runtime Dependencies

Install Ruby from `.ruby-version`, PostgreSQL, and Bun before continuing.

On macOS with Homebrew, PostgreSQL can be started with:

```bash
brew services start postgresql
```

The app uses PostgreSQL databases named `library_app_development` and `library_app_test`. Rails connects using your local PostgreSQL default connection, usually a local socket or port `5432`. No custom PostgreSQL port is required for this setup.

### 2. Install App Dependencies

```bash
bundle install
bun install
```

### 3. Create and Seed the Database

```bash
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed
```

The seed task creates:

- a librarian account
- a member account
- sample books
- sample active and overdue borrowings for the member dashboard

### 4. Start the App

```bash
bin/dev
```

This starts:

- Rails server on `http://localhost:3000`
- Bun build watcher
- Vite dev server

Open `http://localhost:3000` in your browser.

### 5. Optional: Reset Local Data

Use this when you want to rebuild the database from scratch:

```bash
bin/rails db:drop db:create db:migrate db:seed
```

---

## Useful Commands

Run the test suite:

```bash
bundle exec rspec
```

Build frontend assets:

```bash
bun run build
```

Run Rails console:

```bash
bin/rails console
```

Run database migrations:

```bash
bin/rails db:migrate
```

---

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Thought Process](docs/THOUGHT_PROCESS.md)
- [AI Usage](docs/AI_USAGE.md)
- [GenAI Exercise](docs/GENAI_EXERCISE.md)

---

# Demo Credentials

## Librarian

email:
librarian@example.com

password:
Password123

## Member

email:
member@example.com

password:
Password123

---

# Features

- Authentication
- Authorization
- Book CRUD
- Borrowing system
- Search
- Dashboards
- REST API
- React frontend

---

# Architecture

The project follows:

- thin controllers
- service objects
- query objects
- policy-based authorization
- RESTful API design

---

# Main Components

## Services

- BorrowBookService
- ReturnBookService

## Policies

- BookPolicy
- BorrowingPolicy

## Queries

- BooksSearchQuery

---

# Tech Stack

## Backend

- Rails 8
- PostgreSQL
- Devise
- Pundit
- RSpec

## Frontend

- React
- Vite
- Bun
