class BorrowBookService
  Result = Struct.new(:success?, :borrowing, :errors, keyword_init: true)

  def self.call(user:, book:)
    new(user:, book:).call
  end

  def initialize(user:, book:)
    @user = user
    @book = book
  end

  def call
    book.with_lock do
      return failure(["Book is not available"]) unless book.available?

      borrowing = build_borrowing

      return success(borrowing) if borrowing.save

      failure(borrowing.errors.full_messages, borrowing)
    end
  end

  private

  attr_reader :user, :book

  def build_borrowing
    borrowed_at = Time.current

    Borrowing.new(
      user:,
      book:,
      borrowed_at:,
      due_date: borrowed_at + 2.weeks
    )
  end

  def success(borrowing)
    Result.new(success?: true, borrowing:, errors: [])
  end

  def failure(errors, borrowing = nil)
    Result.new(success?: false, borrowing:, errors:)
  end
end
