require "rails_helper"

RSpec.describe MemberDashboardQuery do
  describe "#call" do
    it "returns active borrowings with due dates for the member" do
      member = create(:user)
      active_borrowing = create(:borrowing, user: member, due_date: 2.days.from_now)
      create(:borrowing, user: member, returned_at: Time.current)
      create(:borrowing)

      result = described_class.new(member).call

      expect(result[:role]).to eq("member")
      expect(result[:borrowings]).to contain_exactly(
        hash_including(
          id: active_borrowing.id,
          due_date: active_borrowing.due_date,
          returned_at: nil,
          overdue: false,
          book: hash_including(id: active_borrowing.book.id, title: active_borrowing.book.title)
        )
      )
    end

    it "returns overdue books for the member" do
      member = create(:user)
      overdue_borrowing = create(:borrowing, user: member, borrowed_at: 3.weeks.ago, due_date: 1.week.ago)
      create(:borrowing, user: member, due_date: 1.week.from_now)
      create(:borrowing, borrowed_at: 3.weeks.ago, due_date: 1.week.ago)

      result = described_class.new(member).call

      expect(result[:overdue_books]).to contain_exactly(
        hash_including(
          id: overdue_borrowing.id,
          due_date: overdue_borrowing.due_date,
          book: hash_including(id: overdue_borrowing.book.id, title: overdue_borrowing.book.title)
        )
      )
    end
  end
end
