require "rails_helper"

RSpec.describe "Api::Books", type: :request do
  let(:member) { create(:user) }
  let(:librarian) { create(:user, :librarian) }
  let(:headers) { { "ACCEPT" => "application/json" } }
  let(:valid_params) do
    {
      book: {
        title: "The Bookbinder's Map",
        author: "Iris Calloway",
        genre: "Adventure",
        isbn: "9780063021426",
        total_copies: 6
      }
    }
  end

  let(:invalid_params) do
    {
      book: {
        title: "",
        author: "",
        genre: "",
        isbn: "invalid",
        total_copies: -1
      }
    }
  end

  describe "GET /api/books" do
    it "requires authentication" do
      get api_books_path, headers: headers

      expect(response).to have_http_status(:unauthorized)
    end

    it "allows a member to list books" do
      book = create(:book, title: "A Reader's Compass")

      sign_in member
      get api_books_path, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["books"]).to include(
        hash_including(
          "id" => book.id,
          "title" => "A Reader's Compass",
          "author" => book.author,
          "genre" => book.genre,
          "isbn" => book.isbn,
          "total_copies" => book.total_copies,
          "available_copies" => book.available_copies
        )
      )
    end

    it "includes available copies for each book" do
      book = create(:book, total_copies: 2)
      create(:borrowing, book:)

      sign_in member
      get api_books_path, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["books"]).to include(
        hash_including(
          "id" => book.id,
          "total_copies" => 2,
          "available_copies" => 1
        )
      )
    end

    it "allows a librarian to list books" do
      create(:book)

      sign_in librarian
      get api_books_path, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["books"].size).to eq(1)
      expect(response.parsed_body["pagination"]).to include(
        "page" => 1,
        "per_page" => 5,
        "total_count" => 1,
        "total_pages" => 1,
        "next_page" => nil,
        "previous_page" => nil
      )
    end

    it "paginates books at 5 records per page" do
      6.times do |index|
        create(:book, title: "Book #{index + 1}")
      end

      sign_in member
      get api_books_path, params: { page: 2 }, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["books"].size).to eq(1)
      expect(response.parsed_body["books"].first["title"]).to eq("Book 6")
      expect(response.parsed_body["pagination"]).to include(
        "page" => 2,
        "per_page" => 5,
        "total_count" => 6,
        "total_pages" => 2,
        "next_page" => nil,
        "previous_page" => 1
      )
    end

    it "searches books by title" do
      matching_book = create(:book, title: "The Silent Archive", isbn: "9780143127741")
      create(:book, title: "Paper Lantern Road", isbn: "9780525559474")

      sign_in member
      get api_books_path, params: { q: "silent" }, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["books"]).to contain_exactly(
        hash_including("id" => matching_book.id, "title" => "The Silent Archive")
      )
      expect(response.parsed_body["pagination"]).to include("total_count" => 1)
    end

    it "searches books by author" do
      matching_book = create(:book, title: "The Bookbinder's Map", author: "Iris Calloway", isbn: "9780063021426")
      create(:book, title: "Borrowed Kingdoms", author: "Theo Carver", isbn: "9781250313195")

      sign_in member
      get api_books_path, params: { q: "calloway" }, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["books"]).to contain_exactly(
        hash_including("id" => matching_book.id, "author" => "Iris Calloway")
      )
    end

    it "searches books by genre" do
      matching_book = create(:book, title: "The Librarian of Glass", genre: "Fantasy", isbn: "9780316407045")
      create(:book, title: "First Edition Lies", genre: "Crime", isbn: "9780062963673")

      sign_in member
      get api_books_path, params: { q: "fantasy" }, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["books"]).to contain_exactly(
        hash_including("id" => matching_book.id, "genre" => "Fantasy")
      )
    end

    it "returns an empty paginated response when search has no matches" do
      create(:book, title: "The Reading Room", isbn: "9780525657743")

      sign_in member
      get api_books_path, params: { q: "no-match" }, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["books"]).to eq([])
      expect(response.parsed_body["pagination"]).to include(
        "page" => 1,
        "per_page" => 5,
        "total_count" => 0,
        "total_pages" => 1,
        "next_page" => nil,
        "previous_page" => nil
      )
    end
  end

  describe "GET /api/books/:id" do
    it "requires authentication" do
      book = create(:book)

      get api_book_path(book), headers: headers

      expect(response).to have_http_status(:unauthorized)
    end

    it "allows a member to view a book" do
      book = create(:book)

      sign_in member
      get api_book_path(book), headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body).to include(
        "id" => book.id,
        "title" => book.title,
        "author" => book.author,
        "genre" => book.genre,
        "isbn" => book.isbn,
        "total_copies" => book.total_copies
      )
    end

    it "returns not found for a missing book" do
      sign_in member

      get api_book_path(0), headers: headers

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/books" do
    it "requires authentication" do
      expect do
        post api_books_path, params: valid_params, headers: headers
      end.not_to change(Book, :count)

      expect(response).to have_http_status(:unauthorized)
    end

    it "prevents a member from creating a book" do
      sign_in member

      expect do
        post api_books_path, params: valid_params, headers: headers
      end.not_to change(Book, :count)

      expect(response).to have_http_status(:forbidden)
      expect(response.parsed_body).to eq("error" => "You are not authorized to perform this action")
    end

    it "allows a librarian to create a book" do
      sign_in librarian

      expect do
        post api_books_path, params: valid_params, headers: headers
      end.to change(Book, :count).by(1)

      book = Book.find_by!(isbn: "9780063021426")

      expect(response).to have_http_status(:created)
      expect(response.parsed_body).to include(
        "id" => book.id,
        "title" => "The Bookbinder's Map",
        "author" => "Iris Calloway",
        "genre" => "Adventure",
        "isbn" => "9780063021426",
        "total_copies" => 6,
        "available_copies" => 6
      )
    end

    it "returns validation errors for invalid librarian params" do
      sign_in librarian

      expect do
        post api_books_path, params: invalid_params, headers: headers
      end.not_to change(Book, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to include("title", "author", "genre", "isbn", "total_copies")
    end
  end

  describe "PATCH /api/books/:id" do
    it "requires authentication" do
      book = create(:book)

      patch api_book_path(book), params: { book: { title: "Updated Title" } }, headers: headers

      expect(response).to have_http_status(:unauthorized)
      expect(book.reload.title).not_to eq("Updated Title")
    end

    it "prevents a member from updating a book" do
      book = create(:book)

      sign_in member
      patch api_book_path(book), params: { book: { title: "Updated Title" } }, headers: headers

      expect(response).to have_http_status(:forbidden)
      expect(book.reload.title).not_to eq("Updated Title")
    end

    it "allows a librarian to update a book" do
      book = create(:book)

      sign_in librarian
      patch api_book_path(book), params: { book: { title: "Updated Title" } }, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["title"]).to eq("Updated Title")
      expect(book.reload.title).to eq("Updated Title")
    end

    it "returns validation errors for invalid librarian params" do
      book = create(:book)

      sign_in librarian
      patch api_book_path(book), params: { book: { isbn: "invalid" } }, headers: headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to include("isbn")
      expect(book.reload.isbn).not_to eq("invalid")
    end
  end

  describe "PUT /api/books/:id" do
    it "allows a librarian to update a book" do
      book = create(:book)

      sign_in librarian
      put api_book_path(book), params: { book: { total_copies: 10 } }, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["total_copies"]).to eq(10)
      expect(book.reload.total_copies).to eq(10)
    end
  end

  describe "DELETE /api/books/:id" do
    it "requires authentication" do
      book = create(:book)

      expect do
        delete api_book_path(book), headers: headers
      end.not_to change(Book, :count)

      expect(response).to have_http_status(:unauthorized)
    end

    it "prevents a member from deleting a book" do
      book = create(:book)

      sign_in member

      expect do
        delete api_book_path(book), headers: headers
      end.not_to change(Book, :count)

      expect(response).to have_http_status(:forbidden)
    end

    it "allows a librarian to delete a book" do
      book = create(:book)

      sign_in librarian

      expect do
        delete api_book_path(book), headers: headers
      end.to change(Book, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end
end
