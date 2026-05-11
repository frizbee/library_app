# API Documentation

This document describes the JSON endpoints implemented by the Library Management System.

## Base URL

```text
http://localhost:3000
```

API resources live under `/api`. Authentication endpoints are Devise routes under `/users`.

## Authentication

The API uses Devise cookie-session authentication. A client must log in with `POST /users/sign_in` and send the returned session cookie on subsequent `/api/*` requests.

Most `/api/*` endpoints require an authenticated user.

Roles:

- `member`: can browse books, view own borrowings, and borrow books.
- `librarian`: can manage books, view any borrowing, return books, and access librarian dashboard data.

Common authorization error:

```json
{
  "error": "You are not authorized to perform this action"
}
```

Status: `403 Forbidden`

## Data Shapes

### User

```json
{
  "id": 1,
  "email": "member@example.com",
  "role": "member"
}
```

### Book

```json
{
  "id": 1,
  "title": "Dune",
  "author": "Frank Herbert",
  "genre": "Science Fiction",
  "isbn": "9780441172719",
  "total_copies": 3,
  "available_copies": 2
}
```

### Borrowing

```json
{
  "id": 1,
  "user": {
    "id": 2,
    "email": "member@example.com"
  },
  "book": {
    "id": 1,
    "title": "Dune",
    "author": "Frank Herbert",
    "isbn": "9780441172719"
  },
  "borrowed_at": "2026-05-11T10:00:00.000Z",
  "due_date": "2026-05-25T10:00:00.000Z",
  "returned_at": null
}
```

## Auth Endpoints

### Register

```http
POST /users
```

Creates a user and signs them in. New users default to the `member` role.

Request body:

```json
{
  "user": {
    "email": "member@example.com",
    "password": "Password1",
    "password_confirmation": "Password1"
  }
}
```

Success response:

Status: `201 Created`

```json
{
  "message": "Registered successfully",
  "user": {
    "id": 1,
    "email": "member@example.com",
    "role": "member"
  }
}
```

Validation error:

Status: `422 Unprocessable Entity`

```json
{
  "errors": {
    "email": ["has already been taken"],
    "password": ["must include lowercase letters, uppercase letters, and numbers"]
  }
}
```

Password requirements:

- 8 to 16 characters.
- At least one lowercase letter.
- At least one uppercase letter.
- At least one number.

### Login

```http
POST /users/sign_in
```

Request body:

```json
{
  "user": {
    "email": "member@example.com",
    "password": "Password1"
  }
}
```

Success response:

Status: `200 OK`

```json
{
  "message": "Logged in successfully",
  "user": {
    "id": 1,
    "email": "member@example.com",
    "role": "member"
  }
}
```

Invalid credentials:

Status: `401 Unauthorized`

```json
{
  "error": "Invalid email or password"
}
```

### Logout

```http
DELETE /users/sign_out
```

Success response:

Status: `200 OK`

```json
{
  "message": "Logged out successfully"
}
```

### Current Session

```http
GET /api/session
```

Returns the currently authenticated user.

Authorization: authenticated user.

Success response:

Status: `200 OK`

```json
{
  "user": {
    "id": 1,
    "email": "member@example.com",
    "role": "member"
  }
}
```

## Books

### List Books

```http
GET /api/books
```

Authorization: authenticated user.

Query parameters:

| Parameter | Required | Description |
| --- | --- | --- |
| `q` | No | Searches title, author, and genre using case-insensitive partial matching. |
| `page` | No | Page number for offset pagination. Defaults to `1`. |

Books are ordered by title. Page size is fixed at 5.

Success response:

Status: `200 OK`

```json
{
  "books": [
    {
      "id": 1,
      "title": "Dune",
      "author": "Frank Herbert",
      "genre": "Science Fiction",
      "isbn": "9780441172719",
      "total_copies": 3,
      "available_copies": 2
    }
  ],
  "pagination": {
    "page": 1,
    "per_page": 5,
    "total_count": 1,
    "total_pages": 1,
    "next_page": null,
    "previous_page": null
  }
}
```

Example:

```http
GET /api/books?q=science&page=1
```

### Show Book

```http
GET /api/books/:id
```

Authorization: authenticated user.

Success response:

Status: `200 OK`

```json
{
  "id": 1,
  "title": "Dune",
  "author": "Frank Herbert",
  "genre": "Science Fiction",
  "isbn": "9780441172719",
  "total_copies": 3,
  "available_copies": 2
}
```

### Create Book

```http
POST /api/books
```

Authorization: librarian only.

Request body:

```json
{
  "book": {
    "title": "Dune",
    "author": "Frank Herbert",
    "genre": "Science Fiction",
    "isbn": "978-0-441-17271-9",
    "total_copies": 3
  }
}
```

Success response:

Status: `201 Created`

```json
{
  "id": 1,
  "title": "Dune",
  "author": "Frank Herbert",
  "genre": "Science Fiction",
  "isbn": "9780441172719",
  "total_copies": 3,
  "available_copies": 3
}
```

Validation error:

Status: `422 Unprocessable Entity`

```json
{
  "errors": {
    "title": ["can't be blank"],
    "isbn": ["must be a valid ISBN-10 or ISBN-13"]
  }
}
```

Book validation rules:

- `title`: required, maximum 255 characters.
- `author`: required, maximum 255 characters.
- `genre`: required, maximum 100 characters.
- `isbn`: required, unique, maximum 20 characters, valid ISBN-10 or ISBN-13.
- `total_copies`: required integer greater than or equal to 0.

ISBN values are normalized by removing hyphens and spaces and uppercasing letters.

### Update Book

```http
PATCH /api/books/:id
PUT /api/books/:id
```

Authorization: librarian only.

Request body:

```json
{
  "book": {
    "title": "Dune Messiah",
    "author": "Frank Herbert",
    "genre": "Science Fiction",
    "isbn": "9780593098233",
    "total_copies": 4
  }
}
```

Success response:

Status: `200 OK`

```json
{
  "id": 1,
  "title": "Dune Messiah",
  "author": "Frank Herbert",
  "genre": "Science Fiction",
  "isbn": "9780593098233",
  "total_copies": 4,
  "available_copies": 4
}
```

Validation error:

Status: `422 Unprocessable Entity`

```json
{
  "errors": {
    "total_copies": ["must be greater than or equal to 0"]
  }
}
```

### Delete Book

```http
DELETE /api/books/:id
```

Authorization: librarian only.

Success response:

Status: `204 No Content`

## Borrowings

### Create Borrowing

```http
POST /api/borrowings
```

Borrows a book for the current member. The borrowing due date is set to two weeks after `borrowed_at`.

Authorization: member only.

Request body:

```json
{
  "borrowing": {
    "book_id": 1
  }
}
```

Success response:

Status: `201 Created`

```json
{
  "id": 1,
  "user": {
    "id": 2,
    "email": "member@example.com"
  },
  "book": {
    "id": 1,
    "title": "Dune",
    "author": "Frank Herbert",
    "isbn": "9780441172719"
  },
  "borrowed_at": "2026-05-11T10:00:00.000Z",
  "due_date": "2026-05-25T10:00:00.000Z",
  "returned_at": null
}
```

Conflict errors:

Status: `409 Conflict`

```json
{
  "errors": ["Book is not available"]
}
```

```json
{
  "errors": ["Book is already actively borrowed by this user"]
}
```

Other validation errors:

Status: `422 Unprocessable Entity`

```json
{
  "errors": ["User must be a member"]
}
```

### Show Borrowing

```http
GET /api/borrowings/:id
```

Authorization: borrowing owner or librarian.

Success response:

Status: `200 OK`

```json
{
  "id": 1,
  "user": {
    "id": 2,
    "email": "member@example.com"
  },
  "book": {
    "id": 1,
    "title": "Dune",
    "author": "Frank Herbert",
    "isbn": "9780441172719"
  },
  "borrowed_at": "2026-05-11T10:00:00.000Z",
  "due_date": "2026-05-25T10:00:00.000Z",
  "returned_at": null
}
```

### Return Borrowing

```http
PATCH /api/borrowings/:id/return
```

Marks a borrowing as returned. Calling this endpoint for an already returned borrowing is idempotent and returns the existing borrowing.

Authorization: librarian only.

Success response:

Status: `200 OK`

```json
{
  "id": 1,
  "user": {
    "id": 2,
    "email": "member@example.com"
  },
  "book": {
    "id": 1,
    "title": "Dune",
    "author": "Frank Herbert",
    "isbn": "9780441172719"
  },
  "borrowed_at": "2026-05-11T10:00:00.000Z",
  "due_date": "2026-05-25T10:00:00.000Z",
  "returned_at": "2026-05-12T09:00:00.000Z"
}
```

Validation error:

Status: `422 Unprocessable Entity`

```json
{
  "errors": ["Due date must be after borrowed at"]
}
```

## Dashboard

### Show Dashboard

```http
GET /api/dashboard
```

Returns dashboard data for the current user's role.

Authorization: authenticated user.

### Librarian Dashboard Response

Status: `200 OK`

```json
{
  "role": "librarian",
  "stats": {
    "total_books": 10,
    "total_borrowed_books": 4,
    "books_due_today": 1
  },
  "active_borrowings": [
    {
      "id": 1,
      "user": {
        "id": 2,
        "email": "member@example.com"
      },
      "book": {
        "id": 1,
        "title": "Dune",
        "author": "Frank Herbert",
        "isbn": "9780441172719"
      },
      "borrowed_at": "2026-05-11T10:00:00.000Z",
      "due_date": "2026-05-25T10:00:00.000Z",
      "returned_at": null,
      "overdue": false
    }
  ],
  "overdue_members": [
    {
      "id": 2,
      "email": "member@example.com",
      "overdue_books": [
        {
          "id": 1,
          "title": "Dune",
          "author": "Frank Herbert",
          "due_date": "2026-05-10T10:00:00.000Z"
        }
      ]
    }
  ]
}
```

### Member Dashboard Response

Status: `200 OK`

```json
{
  "role": "member",
  "borrowings": [
    {
      "id": 1,
      "book": {
        "id": 1,
        "title": "Dune",
        "author": "Frank Herbert",
        "isbn": "9780441172719"
      },
      "borrowed_at": "2026-05-11T10:00:00.000Z",
      "due_date": "2026-05-25T10:00:00.000Z",
      "returned_at": null,
      "overdue": false
    }
  ],
  "overdue_books": [
    {
      "id": 1,
      "book": {
        "id": 1,
        "title": "Dune",
        "author": "Frank Herbert",
        "isbn": "9780441172719"
      },
      "due_date": "2026-05-10T10:00:00.000Z"
    }
  ]
}
```

## Status Codes

| Status | Meaning |
| --- | --- |
| `200 OK` | Request succeeded. |
| `201 Created` | Resource was created. |
| `204 No Content` | Resource was deleted. |
| `401 Unauthorized` | Login credentials were invalid, or authentication is required. |
| `403 Forbidden` | Authenticated user is not allowed to perform the action. |
| `404 Not Found` | Requested record does not exist. |
| `409 Conflict` | Book is unavailable or already actively borrowed by the current member. |
| `422 Unprocessable Entity` | Validation failed. |

## Seed Accounts

Librarian:

```text
email: librarian@example.com
password: password123
```

Member:

```text
email: member@example.com
password: password123
```
