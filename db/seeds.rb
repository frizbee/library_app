User.find_or_initialize_by(email: "librarian@example.com").tap do |user|
  user.password = "password123"
  user.password_confirmation = "password123"
  user.role = :librarian
  user.save!
end

User.find_or_initialize_by(email: "member@example.com").tap do |user|
  user.password = "password123"
  user.password_confirmation = "password123"
  user.role = :member
  user.save!
end
