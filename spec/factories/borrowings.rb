FactoryBot.define do
  factory :borrowing do
    user
    book
    borrowed_at { Time.current }
    due_date { borrowed_at&.+(2.weeks) || 2.weeks.from_now }
    returned_at { nil }
  end
end
