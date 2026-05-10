FactoryBot.define do
  factory :book do
    title { "The Silent Archive" }
    author { "Miriam Hale" }
    genre { "Literary Fiction" }
    sequence(:isbn) { |n| "978014312#{n.to_s.rjust(4, '0')}" }
    total_copies { 1 }
  end
end
