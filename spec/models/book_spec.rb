require 'rails_helper'

RSpec.describe Book, type: :model do
  it "is valid with book attributes" do
    book = build(:book)

    expect(book).to be_valid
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
