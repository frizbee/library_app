require "rails_helper"

RSpec.describe ReturnBookService do
  describe ".call" do
    it "marks an active borrowing as returned" do
      borrowing = create(:borrowing)

      result = described_class.call(borrowing:)

      expect(result).to be_success
      expect(result.borrowing.returned_at).to be_present
      expect(borrowing.reload.returned_at).to be_present
    end

    it "increments available copies by removing the active borrowing" do
      book = create(:book, total_copies: 1)
      borrowing = create(:borrowing, book:)

      expect do
        result = described_class.call(borrowing:)
        expect(result).to be_success
      end.to change { book.reload.available_copies }.from(0).to(1)
    end

    it "does not change available copies when the borrowing is already returned" do
      book = create(:book, total_copies: 1)
      borrowing = create(:borrowing, book:, returned_at: Time.current)

      expect do
        result = described_class.call(borrowing:)
        expect(result).to be_success
      end.not_to change { book.reload.available_copies }
    end
  end
end
