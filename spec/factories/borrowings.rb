FactoryBot.define do
  factory :borrowing do
    user { nil }
    book { nil }
    borrowed_at { "2026-05-09 12:19:59" }
    due_date { "2026-05-09 12:19:59" }
    returned_at { "2026-05-09 12:19:59" }
  end
end
