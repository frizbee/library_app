class Book < ApplicationRecord
  has_many :borrowings, dependent: :destroy

  normalizes :title, with: ->(value) { value.strip }
  normalizes :author, with: ->(value) { value.strip }
  normalizes :genre, with: ->(value) { value.strip }
  normalizes :isbn, with: ->(value) { value.delete("- ").upcase }

  validates :title, presence: true, length: { maximum: 255 }
  validates :author, presence: true, length: { maximum: 255 }
  validates :genre, presence: true, length: { maximum: 100 }
  validates :isbn,
            presence: true,
            uniqueness: { case_sensitive: false },
            length: { maximum: 20 },
            format: { with: /\A(?:\d{9}[\dX]|\d{13})\z/, message: "must be a valid ISBN-10 or ISBN-13" }
  validates :total_copies,
            presence: true,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  def active_borrowings_count
    borrowings.active.count
  end

  def available_copies
    total_copies - active_borrowings_count
  end

  def available?
    available_copies.positive?
  end
end
