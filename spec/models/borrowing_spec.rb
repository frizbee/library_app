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
  end
end
