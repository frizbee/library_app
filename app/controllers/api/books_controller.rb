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
