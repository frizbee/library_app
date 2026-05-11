class LibrarianDashboardQuery
  def call
    {
      role: "librarian",
      stats: stats,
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

  def overdue_book_json(borrowing)
    {
      id: borrowing.book.id,
      title: borrowing.book.title,
      author: borrowing.book.author,
      due_date: borrowing.due_date
    }
  end
end
