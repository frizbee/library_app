User.find_or_initialize_by(email: "librarian@example.com").tap do |user|
  user.password = "Password123"
  user.password_confirmation = "Password123"
  user.role = :librarian
  user.save!
end

member = User.find_or_initialize_by(email: "member@example.com").tap do |user|
  user.password = "Password123"
  user.password_confirmation = "Password123"
  user.role = :member
  user.save!
end

load Rails.root.join("db/seeds/books.rb")

seed_borrowings = [
  { isbn: "9780143127741", borrowed_at: 4.weeks.ago, due_date: 2.weeks.ago },
  { isbn: "9780062315007", borrowed_at: 3.weeks.ago, due_date: 1.week.ago },
  { isbn: "9780345539847", borrowed_at: 3.days.ago, due_date: 11.days.from_now }
]

seed_borrowings.each do |attributes|
  book = Book.find_by!(isbn: attributes[:isbn])
  borrowing = Borrowing.active.find_or_initialize_by(user: member, book: book)

  borrowing.borrowed_at = attributes[:borrowed_at]
  borrowing.due_date = attributes[:due_date]
  borrowing.save!
end
