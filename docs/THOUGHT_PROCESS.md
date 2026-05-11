# Thought Process

## Why this stack

- Rails 8 for rapid backend development and strong conventions
- React + Vite for a modern frontend development experience
- PostgreSQL as the relational database
- Pundit for authorization and policy-based access control
- Devise for authentication and a faster, more reliable setup compared to implementing custom authentication from scratch

I chose React because I consider it a solid long-term choice for modern applications and because of my previous experience building scalable frontend architectures with it.

---

## Architecture

I chose a monolithic architecture to keep the application:

- simple
- maintainable
- easy to deploy
- easy to review during the interview process

For the current project scope, I believe a Rails monolith is more appropriate than splitting the frontend and backend into separate applications.

---

## Backend Organization

The backend follows common Rails best practices:

- Thin controllers
- Business logic extracted into service objects
- Authorization handled through Pundit policies
- Query objects for reusable search logic
- RESTful API conventions

---

## Edge Cases Considered

- Prevent duplicate active borrowings
- Prevent borrowing unavailable books
- Track overdue books
- Restrict book management actions to librarians only
- Ensure returned books become available again

---

## AI Usage

I used ChatGPT and Claude Code to:

- scaffold repetitive CRUD code
- generate initial RSpec examples
- discuss architecture decisions
- review possible edge cases
- speed up boilerplate generation

All AI-generated code was manually reviewed and adjusted to follow Rails conventions, project requirements, and maintainable coding practices.

---

## Manual Validation

I manually reviewed and tested:

- Authorization flows
- API responses
- Validation errors
- Borrow/return workflows
- Edge cases related to book availability and overdue records

---

## Possible Future Improvements

Potential future improvements include:

- Pagination
- Advanced filtering and search
- Email notifications for overdue books
- Background jobs
- Audit logs
- API versioning
- Improved dashboard analytics
- Docker setup for easier onboarding

For larger datasets, search performance could be improved by:

- adding PostgreSQL trigram indexes (`pg_trgm`)
- implementing PostgreSQL full-text search
- introducing dedicated search tools such as Elasticsearch if needed
