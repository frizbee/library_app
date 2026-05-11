require 'rails_helper'

RSpec.describe Borrowing, type: :model do
  describe "associations" do
    it "belongs to a user" do
      borrowing = build(:borrowing)

      expect(borrowing.user).to be_a(User)
    end

    it "belongs to a book" do
      borrowing = build(:borrowing)

      expect(borrowing.book).to be_a(Book)
    end
  end

  describe "validations" do
    it "is valid with a user, book, borrowed at, and due date" do
      expect(build(:borrowing)).to be_valid
    end

    it "requires a user" do
      borrowing = build(:borrowing, user: nil)

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:user]).to be_present
    end

    it "requires a book" do
      borrowing = build(:borrowing, book: nil)

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:book]).to be_present
    end

    it "requires borrowed at" do
      borrowing = build(:borrowing, borrowed_at: nil)

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:borrowed_at]).to include("can't be blank")
    end

    it "requires due date" do
      borrowing = build(:borrowing, due_date: nil)

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:due_date]).to include("can't be blank")
    end

    it "requires due date to be after borrowed at" do
      borrowed_at = Time.current
      borrowing = build(:borrowing, borrowed_at:, due_date: borrowed_at)

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:due_date]).to include("must be after borrowed at")
    end

    it "requires the user to be a member" do
      borrowing = build(:borrowing, user: build(:user, :librarian))

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:user]).to include("must be a member")
    end

    it "prevents duplicate active borrowings for the same user and book" do
      user = create(:user)
      book = create(:book)
      create(:borrowing, user:, book:)

      borrowing = build(:borrowing, user:, book:)

      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:book]).to include("is already actively borrowed by this user")
    end

    it "allows borrowing the same book after the previous borrowing is returned" do
      user = create(:user)
      book = create(:book)
      create(:borrowing, user:, book:, returned_at: Time.current)

      borrowing = build(:borrowing, user:, book:)

      expect(borrowing).to be_valid
    end
  end

  describe "scopes" do
    it "returns active borrowings" do
      active_borrowing = create(:borrowing)
      create(:borrowing, returned_at: Time.current)

      expect(described_class.active).to contain_exactly(active_borrowing)
    end

    it "returns returned borrowings" do
      create(:borrowing)
      returned_borrowing = create(:borrowing, returned_at: Time.current)

      expect(described_class.returned).to contain_exactly(returned_borrowing)
    end

    it "returns overdue borrowings" do
      overdue_borrowing = create(:borrowing, borrowed_at: 3.weeks.ago, due_date: 1.week.ago)
      create(:borrowing, borrowed_at: 1.day.ago, due_date: 1.week.from_now)
      create(:borrowing, borrowed_at: 3.weeks.ago, due_date: 1.week.ago, returned_at: Time.current)

      expect(described_class.overdue).to contain_exactly(overdue_borrowing)
    end
  end

  describe "status helpers" do
    it "is active when it has not been returned" do
      expect(build(:borrowing, returned_at: nil)).to be_active
    end

    it "is not active when it has been returned" do
      expect(build(:borrowing, returned_at: Time.current)).not_to be_active
    end

    it "is overdue when active and past due" do
      borrowing = build(:borrowing, borrowed_at: 3.weeks.ago, due_date: 1.week.ago, returned_at: nil)

      expect(borrowing).to be_overdue
    end

    it "is not overdue when returned" do
      borrowing = build(:borrowing, borrowed_at: 3.weeks.ago, due_date: 1.week.ago, returned_at: Time.current)

      expect(borrowing).not_to be_overdue
    end

    it "is not overdue before due date" do
      borrowing = build(:borrowing, borrowed_at: Time.current, due_date: 1.week.from_now, returned_at: nil)

      expect(borrowing).not_to be_overdue
    end
  end
end
