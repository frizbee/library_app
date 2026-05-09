FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "Password123" }
    password_confirmation { "Password123" }
    role { :member }

    trait :librarian do
      role { :librarian }
    end
  end
end
