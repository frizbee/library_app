require "rails_helper"

RSpec.describe BooksSearchQuery do
  it "returns the original relation when query is blank" do
    book = create(:book)

    result = described_class.new(Book.all, " ").call

    expect(result).to contain_exactly(book)
  end

  it "searches by title" do
    matching_book = create(:book, title: "The Silent Archive", isbn: "9780143127741")
    create(:book, title: "Paper Lantern Road", isbn: "9780525559474")

    result = described_class.new(Book.all, "silent").call

    expect(result).to contain_exactly(matching_book)
  end

  it "searches by author" do
    matching_book = create(:book, author: "Iris Calloway", isbn: "9780063021426")
    create(:book, author: "Theo Carver", isbn: "9781250313195")

    result = described_class.new(Book.all, "calloway").call

    expect(result).to contain_exactly(matching_book)
  end

  it "searches by genre" do
    matching_book = create(:book, genre: "Fantasy", isbn: "9780316407045")
    create(:book, genre: "Crime", isbn: "9780062963673")

    result = described_class.new(Book.all, "fantasy").call

    expect(result).to contain_exactly(matching_book)
  end
end
