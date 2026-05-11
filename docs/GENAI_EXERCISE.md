# GenAI Exercise: Books API Controller

## Goal

Use a GenAI coding tool to help implement a RESTful Books API for this Library Management System.

The API should support:

- Listing books
- Showing book details
- Creating books
- Updating books
- Deleting books
- Authentication for all book endpoints
- Authorization so members can view books and librarians can manage books
- RSpec coverage for successful and failing request paths

---

## Prompt Used

This is the real prompt used during the project, also documented in `docs/AI_USAGE.md`:

```txt
implement books controller with policy, create private method librarian? with user&.librarian? and use it in create update destroy methods, rspec all methods/requests success and failing
```

Before implementation, I also used planning mode with this prompt:

```txt
plan book controller with policy, member can only view books, librarian can create, edit, update, delete (full CRUD)
```

---

## Representative AI Output

The AI proposed a Rails API controller following standard CRUD actions, Pundit authorization, strong params, and explicit JSON responses. The implementation was then reviewed and improved during development.

```ruby
class Api::BooksController < ApplicationController
  before_action :authenticate_user!
  before_action :set_book, only: %i[show update destroy]

  def index
    authorize Book
    render json: books_json(Book.order(:title))
  end

  def show
    authorize @book
    render json: book_json(@book)
  end

  def create
    book = Book.new(book_params)
    authorize book

    if book.save
      render json: book_json(book), status: :created
    else
      render json: { errors: book.errors.to_hash }, status: :unprocessable_entity
    end
  end

  def update
    authorize @book

    if @book.update(book_params)
      render json: book_json(@book)
    else
      render json: { errors: @book.errors.to_hash }, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @book

    @book.destroy!
    head :no_content
  end

  private

  def set_book
    @book = Book.find(params[:id])
  end

  def book_params
    params.require(:book).permit(:title, :author, :genre, :isbn, :total_copies)
  end

  def books_json(books)
    books.map { |book| book_json(book) }
  end

  def book_json(book)
    {
      id: book.id,
      title: book.title,
      author: book.author,
      genre: book.genre,
      isbn: book.isbn,
      total_copies: book.total_copies
    }
  end
end
```

The related policy output used role-based authorization:

```ruby
class BookPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    user.present?
  end

  def create?
    librarian?
  end

  def update?
    librarian?
  end

  def destroy?
    librarian?
  end

  private

  def librarian?
    user&.librarian?
  end
end
```

---

## Final Project Version

The final controller kept the same structure but was improved for the actual product requirements:

- Added search through `BooksSearchQuery`.
- Added pagination with Pagy.
- Added `available_copies` to the JSON response so the frontend can show availability.
- Kept controller logic thin by moving search behavior out of the controller.

```ruby
class Api::BooksController < ApplicationController
  before_action :authenticate_user!
  before_action :set_book, only: %i[show update destroy]

  def index
    authorize Book
    books_scope = BooksSearchQuery.new(Book.all, params[:q]).call.order(:title)

    pagy, books = pagy(:offset, books_scope, limit: 5)

    render json: {
      books: books_json(books),
      pagination: pagination_json(pagy)
    }
  end

  def show
    authorize @book

    render json: book_json(@book)
  end

  def create
    book = Book.new(book_params)
    authorize book

    if book.save
      render json: book_json(book), status: :created
    else
      render json: { errors: book.errors.to_hash }, status: :unprocessable_entity
    end
  end

  def update
    authorize @book

    if @book.update(book_params)
      render json: book_json(@book)
    else
      render json: { errors: @book.errors.to_hash }, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @book

    @book.destroy!
    head :no_content
  end

  private

  def set_book
    @book = Book.find(params[:id])
  end

  def book_params
    params.require(:book).permit(:title, :author, :genre, :isbn, :total_copies)
  end

  def books_json(books)
    books.map { |book| book_json(book) }
  end

  def book_json(book)
    {
      id: book.id,
      title: book.title,
      author: book.author,
      genre: book.genre,
      isbn: book.isbn,
      total_copies: book.total_copies,
      available_copies: book.available_copies
    }
  end

  def pagination_json(pagy)
    {
      page: pagy.page,
      per_page: pagy.limit,
      total_count: pagy.count,
      total_pages: pagy.pages,
      next_page: pagy.next,
      previous_page: pagy.previous
    }
  end
end
```

---

## Validation Process

I validated the AI output by checking:

- Routes followed REST conventions: `GET`, `POST`, `PATCH`, `PUT`, and `DELETE /api/books`.
- All actions required authentication.
- Pundit authorization was applied to every action.
- Members could only list and view books.
- Librarians could create, update, and delete books.
- Strong params only allowed expected book fields.
- Validation errors returned `422 Unprocessable Entity`.
- Successful create returned `201 Created`.
- Successful delete returned `204 No Content`.
- Missing records returned `404 Not Found` in request specs.
- RSpec request and policy specs covered success and failure paths.

The relevant verification command from the implementation was:

```bash
bundle exec rspec spec/policies/book_policy_spec.rb spec/requests/api/books_spec.rb spec/models spec/requests spec/policies
```

The result documented in `docs/AI_USAGE.md` was:

```txt
64 examples, 0 failures
```

---

## Corrections and Improvements

The AI-generated version was useful but needed refinement:

- The initial controller listed all books without search, so I added `BooksSearchQuery`.
- The initial response did not include availability, so I added `available_copies`.
- For frontend usability, I added pagination metadata.
- The missing-record spec initially expected `ActiveRecord::RecordNotFound`; I corrected it to assert the actual `404 Not Found` response.
- I kept JSON formatting explicit in controller helper methods instead of returning raw models.
- I kept authorization in `BookPolicy` rather than embedding role checks in controller actions.

---

## Edge Cases

Important edge cases covered or considered:

- Unauthenticated user tries to list books.
- Member tries to create a book.
- Member tries to update a book.
- Member tries to delete a book.
- Librarian creates a book with invalid attributes.
- Librarian updates a book with invalid attributes.
- Request asks for a missing book.
- Search returns no results.
- Book has no available copies.
- ISBN normalization and validation.

---

## Quality Assessment

I assessed the implementation by checking:

- The controller stayed thin and readable.
- Authorization was centralized in Pundit.
- Search behavior was extracted into a query object.
- Response shape was stable for the React frontend.
- Specs covered authentication, authorization, validation errors, and success paths.
- HTTP status codes matched API expectations.
- The final code followed idiomatic Rails conventions without unnecessary abstraction.
