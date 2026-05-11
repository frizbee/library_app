require "rails_helper"

RSpec.describe LibrarianDashboardQuery do
  describe "#call" do
    it "returns librarian dashboard stats" do
      create_list(:book, 2)
      create(:borrowing, borrowed_at: Time.zone.now - 1.hour, due_date: Time.zone.now + 1.hour)
      create(:borrowing, due_date: 1.week.from_now)
      create(:borrowing, returned_at: Time.current)

      result = described_class.new.call

      expect(result[:role]).to eq("librarian")
      expect(result[:stats]).to include(
        total_books: Book.count,
        total_borrowed_books: 2,
        books_due_today: 1
      )
    end

    it "returns members with overdue books" do
      overdue_member = create(:user, email: "overdue@example.com")
      overdue_borrowing = create(:borrowing, user: overdue_member, borrowed_at: 3.weeks.ago, due_date: 1.week.ago)
      create(:borrowing, due_date: 1.week.from_now)
      create(:borrowing, borrowed_at: 3.weeks.ago, due_date: 1.week.ago, returned_at: Time.current)

      result = described_class.new.call

      expect(result[:overdue_members]).to contain_exactly(
        hash_including(
          id: overdue_member.id,
          email: "overdue@example.com",
          overdue_books: contain_exactly(
            hash_including(
              id: overdue_borrowing.book.id,
              title: overdue_borrowing.book.title,
              due_date: overdue_borrowing.due_date
            )
          )
        )
      )
    end

    it "returns active borrowings with user and book details" do
      member = create(:user, email: "borrower@example.com")
      active_borrowing = create(:borrowing, user: member, borrowed_at: 1.day.ago, due_date: 1.week.from_now)
      create(:borrowing, user: member, returned_at: Time.current)

      result = described_class.new.call

      expect(result[:active_borrowings]).to contain_exactly(
        hash_including(
          id: active_borrowing.id,
          user: {
            id: member.id,
            email: "borrower@example.com"
          },
          book: {
            id: active_borrowing.book.id,
            title: active_borrowing.book.title,
            author: active_borrowing.book.author,
            isbn: active_borrowing.book.isbn
          },
          borrowed_at: active_borrowing.borrowed_at,
          due_date: active_borrowing.due_date,
          returned_at: nil,
          overdue: false
        )
      )
    end
  end
end
