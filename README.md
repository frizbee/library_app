# Library App

A full-stack Library Management System built with:

- Ruby on Rails 8
- React
- Vite
- PostgreSQL

---

# Requirements

- Ruby 3.x
- PostgreSQL
- Bun

---

# Setup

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

# Test Suite

Run:

```bash
bundle exec rspec
```

---

# Demo Credentials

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
