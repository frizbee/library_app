class MemberDashboardQuery
  def initialize(user)
    @user = user
  end

  def call
    active_borrowings = user.borrowings.active.includes(:book).order(due_date: :asc)
    overdue_borrowings = user.borrowings.overdue.includes(:book).order(due_date: :asc)

    {
      role: "member",
      borrowings: active_borrowings.map { |borrowing| borrowing_json(borrowing) },
      overdue_books: overdue_borrowings.map { |borrowing| overdue_book_json(borrowing) }
    }
  end

  private

  attr_reader :user

  def borrowing_json(borrowing)
    {
      id: borrowing.id,
      book: book_json(borrowing.book),
      borrowed_at: borrowing.borrowed_at,
      due_date: borrowing.due_date,
      returned_at: borrowing.returned_at,
      overdue: borrowing.overdue?
    }
  end

  def overdue_book_json(borrowing)
    {
      id: borrowing.id,
      book: book_json(borrowing.book),
      due_date: borrowing.due_date
    }
  end

  def book_json(book)
    {
      id: book.id,
      title: book.title,
      author: book.author,
      isbn: book.isbn
    }
  end
end
