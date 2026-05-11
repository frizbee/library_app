class Api::BorrowingsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_borrowing, only: %i[show return]

  def index
    authorize Borrowing

    borrowings = current_user.librarian? ? Borrowing.includes(:book, :user).order(created_at: :desc) : current_user.borrowings.includes(:book, :user).order(created_at: :desc)

    render json: borrowings.map { |borrowing| borrowing_json(borrowing) }
  end

  def show
    authorize @borrowing

    render json: borrowing_json(@borrowing)
  end

  def create
    book = Book.find(borrowing_params[:book_id])
    borrowing = Borrowing.new(user: current_user, book:)
    authorize borrowing

    result = BorrowBookService.call(user: current_user, book:)

    if result.success?
      render json: borrowing_json(result.borrowing), status: :created
    else
      render json: { errors: result.errors }, status: borrowing_failure_status(result.errors)
    end
  end

  def return
    authorize @borrowing, :return?

    result = ReturnBookService.call(borrowing: @borrowing)

    if result.success?
      render json: borrowing_json(result.borrowing)
    else
      render json: { errors: result.errors }, status: :unprocessable_entity
    end
  end

  private

  def set_borrowing
    @borrowing = Borrowing.includes(:book, :user).find(params[:id])
  end

  def borrowing_params
    params.require(:borrowing).permit(:book_id)
  end

  def borrowing_failure_status(errors)
    conflict_errors = [
      "Book is not available",
      "Book is already actively borrowed by this user"
    ]

    (errors & conflict_errors).any? ? :conflict : :unprocessable_entity
  end

  def borrowing_json(borrowing)
    {
      id: borrowing.id,
      user: {
        id: borrowing.user.id,
        email: borrowing.user.email
      },
      book: {
        id: borrowing.book.id,
        title: borrowing.book.title,
        author: borrowing.book.author,
        isbn: borrowing.book.isbn
      },
      borrowed_at: borrowing.borrowed_at,
      due_date: borrowing.due_date,
      returned_at: borrowing.returned_at
    }
  end
end
