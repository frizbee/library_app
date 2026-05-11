require "rails_helper"

RSpec.describe BorrowBookService do
  describe ".call" do
    it "creates a borrowing for an available book" do
      user = create(:user)
      book = create(:book, total_copies: 1)

      expect do
        result = described_class.call(user:, book:)

        expect(result).to be_success
        expect(result.borrowing).to be_persisted
      end.to change(Borrowing, :count).by(1)
    end

    it "sets borrowed at and due date two weeks apart" do
      user = create(:user)
      book = create(:book)

      result = described_class.call(user:, book:)

      expect(result.borrowing.borrowed_at).to be_present
      expect(result.borrowing.due_date).to be_within(1.second).of(result.borrowing.borrowed_at + 2.weeks)
    end

    it "fails when the book is unavailable" do
      user = create(:user)
      book = create(:book, total_copies: 1)
      create(:borrowing, book:)

      expect do
        result = described_class.call(user:, book:)

        expect(result).not_to be_success
        expect(result.errors).to include("Book is not available")
      end.not_to change(Borrowing, :count)
    end

    it "fails when the user already has an active borrowing for the book" do
      user = create(:user)
      book = create(:book, total_copies: 2)
      create(:borrowing, user:, book:)

      expect do
        result = described_class.call(user:, book:)

        expect(result).not_to be_success
        expect(result.errors).to include("Book is already actively borrowed by this user")
      end.not_to change(Borrowing, :count)
    end

    it "fails when the user is not a member" do
      user = create(:user, :librarian)
      book = create(:book)

      expect do
        result = described_class.call(user:, book:)

        expect(result).not_to be_success
        expect(result.errors).to include("User must be a member")
      end.not_to change(Borrowing, :count)
    end

    it "allows borrowing the same book after the previous borrowing is returned" do
      user = create(:user)
      book = create(:book, total_copies: 1)
      create(:borrowing, user:, book:, returned_at: Time.current)

      expect do
        result = described_class.call(user:, book:)

        expect(result).to be_success
      end.to change(Borrowing, :count).by(1)
    end
  end
end
