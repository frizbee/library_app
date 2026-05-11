require 'rails_helper'

RSpec.describe Book, type: :model do
  describe "associations" do
    it "has many borrowings" do
      book = create(:book)
      borrowing = create(:borrowing, book:)

      expect(book.borrowings).to contain_exactly(borrowing)
    end
  end

  describe "validations" do
    it "is valid with book attributes" do
      book = build(:book)

      expect(book).to be_valid
    end

    it "requires a title" do
      book = build(:book, title: nil)

      expect(book).not_to be_valid
      expect(book.errors[:title]).to include("can't be blank")
    end

    it "requires a title with at most 255 characters" do
      book = build(:book, title: "a" * 256)

      expect(book).not_to be_valid
      expect(book.errors[:title]).to include("is too long (maximum is 255 characters)")
    end

    it "requires an author" do
      book = build(:book, author: nil)

      expect(book).not_to be_valid
      expect(book.errors[:author]).to include("can't be blank")
    end

    it "requires an author with at most 255 characters" do
      book = build(:book, author: "a" * 256)

      expect(book).not_to be_valid
      expect(book.errors[:author]).to include("is too long (maximum is 255 characters)")
    end

    it "requires a genre" do
      book = build(:book, genre: nil)

      expect(book).not_to be_valid
      expect(book.errors[:genre]).to include("can't be blank")
    end

    it "requires a genre with at most 100 characters" do
      book = build(:book, genre: "a" * 101)

      expect(book).not_to be_valid
      expect(book.errors[:genre]).to include("is too long (maximum is 100 characters)")
    end

    it "requires an isbn" do
      book = build(:book, isbn: nil)

      expect(book).not_to be_valid
      expect(book.errors[:isbn]).to include("can't be blank")
    end

    it "requires a unique isbn" do
      create(:book, isbn: "9780134456478")
      book = build(:book, isbn: "9780134456478")

      expect(book).not_to be_valid
      expect(book.errors[:isbn]).to include("has already been taken")
    end

    it "requires a valid ISBN-10 or ISBN-13 format" do
      book = build(:book, isbn: "INVALID")

      expect(book).not_to be_valid
      expect(book.errors[:isbn]).to include("must be a valid ISBN-10 or ISBN-13")
    end

    it "accepts an ISBN-10 ending with X" do
      book = build(:book, isbn: "030640615X")

      expect(book).to be_valid
    end

    it "requires total copies" do
      book = build(:book, total_copies: nil)

      expect(book).not_to be_valid
      expect(book.errors[:total_copies]).to include("can't be blank")
    end

    it "requires total copies to be an integer" do
      book = build(:book, total_copies: 1.5)

      expect(book).not_to be_valid
      expect(book.errors[:total_copies]).to include("must be an integer")
    end

    it "requires total copies to be greater than or equal to zero" do
      book = build(:book, total_copies: -1)

      expect(book).not_to be_valid
      expect(book.errors[:total_copies]).to include("must be greater than or equal to 0")
    end
  end

  describe "normalization" do
    it "strips title, author, and genre" do
      book = build(:book, title: "  Title  ", author: "  Author  ", genre: "  Genre  ")

      book.valid?

      expect(book.title).to eq("Title")
      expect(book.author).to eq("Author")
      expect(book.genre).to eq("Genre")
    end

    it "removes spaces and hyphens from isbn and upcases it" do
      book = build(:book, isbn: "0-306-40615-x")

      book.valid?

      expect(book.isbn).to eq("030640615X")
    end
  end

  describe "availability" do
    it "counts active borrowings" do
      book = create(:book, total_copies: 2)
      create(:borrowing, book:)
      create(:borrowing, book:, returned_at: Time.current)

      expect(book.active_borrowings_count).to eq(1)
    end

    it "calculates available copies" do
      book = create(:book, total_copies: 3)
      create(:borrowing, book:)

      expect(book.available_copies).to eq(2)
    end

    it "decrements available copies when a book is borrowed" do
      book = create(:book, total_copies: 2)

      expect do
        create(:borrowing, book:)
      end.to change { book.reload.available_copies }.from(2).to(1)
    end

    it "increments available copies when a book is returned" do
      book = create(:book, total_copies: 1)
      borrowing = create(:borrowing, book:)

      expect do
        borrowing.update!(returned_at: Time.current)
      end.to change { book.reload.available_copies }.from(0).to(1)
    end

    it "is unavailable when total copies is zero" do
      book = create(:book, total_copies: 0)

      expect(book.available_copies).to eq(0)
      expect(book).not_to be_available
    end

    it "becomes unavailable after multiple users borrow all copies" do
      book = create(:book, total_copies: 2)

      create(:borrowing, user: create(:user), book:)
      create(:borrowing, user: create(:user), book:)

      expect(book.reload.available_copies).to eq(0)
      expect(book).not_to be_available
    end

    it "is available when active borrowings are fewer than total copies" do
      book = create(:book, total_copies: 2)
      create(:borrowing, book:)

      expect(book).to be_available
    end

    it "is unavailable when active borrowings equal total copies" do
      book = create(:book, total_copies: 1)
      create(:borrowing, book:)

      expect(book).not_to be_available
    end

    it "does not count returned borrowings against availability" do
      book = create(:book, total_copies: 1)
      create(:borrowing, book:, returned_at: Time.current)

      expect(book).to be_available
    end
  end

  it "persists title, author, genre, isbn, and total copies" do
    book = create(
      :book,
      title: "Practical Object-Oriented Design",
      author: "Sandi Metz",
      genre: "Programming",
      isbn: "9780134456478",
      total_copies: 3
    )

    expect(book.reload).to have_attributes(
      title: "Practical Object-Oriented Design",
      author: "Sandi Metz",
      genre: "Programming",
      isbn: "9780134456478",
      total_copies: 3
    )
  end
end
