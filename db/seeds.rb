User.find_or_initialize_by(email: "librarian@example.com").tap do |user|
  user.password = "Password123"
  user.password_confirmation = "Password123"
  user.role = :librarian
  user.save!
end

User.find_or_initialize_by(email: "member@example.com").tap do |user|
  user.password = "Password123"
  user.password_confirmation = "Password123"
  user.role = :member
  user.save!
end

load Rails.root.join("db/seeds/books.rb")
