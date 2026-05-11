class LibrarianDashboardQuery
  def call
    {
      role: "librarian",
      stats: stats,
      active_borrowings: active_borrowings,
      overdue_members: overdue_members
    }
  end

  private

  def stats
    {
      total_books: Book.count,
      total_borrowed_books: Borrowing.active.count,
      books_due_today: Borrowing.active.where(due_date: Time.zone.today.all_day).count
    }
  end

  def overdue_members
    Borrowing.overdue.includes(:book, :user).group_by(&:user).map do |user, borrowings|
      {
        id: user.id,
        email: user.email,
        overdue_books: borrowings.map { |borrowing| overdue_book_json(borrowing) }
      }
    end
  end

  def active_borrowings
    Borrowing.active.includes(:book, :user).order(due_date: :asc).map do |borrowing|
      borrowing_json(borrowing)
    end
  end

  def borrowing_json(borrowing)
    {
      id: borrowing.id,
      user: user_json(borrowing.user),
      book: book_json(borrowing.book),
      borrowed_at: borrowing.borrowed_at,
      due_date: borrowing.due_date,
      returned_at: borrowing.returned_at,
      overdue: borrowing.overdue?
    }
  end

  def overdue_book_json(borrowing)
    {
      id: borrowing.book.id,
      title: borrowing.book.title,
      author: borrowing.book.author,
      due_date: borrowing.due_date
    }
  end

  def user_json(user)
    {
      id: user.id,
      email: user.email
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
