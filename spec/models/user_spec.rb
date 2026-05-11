require 'rails_helper'

RSpec.describe User, type: :model do
  describe "associations" do
    it "has many borrowings" do
      user = create(:user)
      borrowing = create(:borrowing, user:)

      expect(user.borrowings).to contain_exactly(borrowing)
    end

    it "has many borrowed books through borrowings" do
      user = create(:user)
      book = create(:book)
      create(:borrowing, user:, book:)

      expect(user.borrowed_books).to contain_exactly(book)
    end
  end

  describe "roles" do
    it "defaults new users to member" do
      user = described_class.new

      expect(user.role).to eq("member")
      expect(user).to be_member
    end

    it "supports librarian users" do
      user = build(:user, :librarian)

      expect(user.role).to eq("librarian")
      expect(user).to be_librarian
    end
  end

  describe "validations" do
    it "is valid with an email, password, and role" do
      expect(build(:user)).to be_valid
    end

    it "requires an email" do
      user = build(:user, email: nil)

      expect(user).not_to be_valid
      expect(user.errors[:email]).to be_present
    end

    it "requires a unique email" do
      create(:user, email: "member@example.com")
      user = build(:user, email: "member@example.com")

      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("has already been taken")
    end

    it "requires a unique email regardless of case" do
      create(:user, email: "member@example.com")
      user = build(:user, email: "MEMBER@example.com")

      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("has already been taken")
    end

    it "requires a valid email format" do
      user = build(:user, email: "invalid-email")

      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("is invalid")
    end

    it "requires an email with at most 255 characters" do
      email = "#{'a' * 244}@example.com"
      user = build(:user, email:)

      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("is too long (maximum is 255 characters)")
    end

    it "requires a password" do
      user = described_class.new(email: "member@example.com", role: :member)

      expect(user).not_to be_valid
      expect(user.errors[:password]).to be_present
    end

    it "requires a password with at least 8 characters" do
      user = build(:user, password: "Pass123", password_confirmation: "Pass123")

      expect(user).not_to be_valid
      expect(user.errors[:password]).to include("is too short (minimum is 8 characters)")
    end

    it "requires a password with at most 16 characters" do
      password = "Password123456789"
      user = build(:user, password:, password_confirmation: password)

      expect(user).not_to be_valid
      expect(user.errors[:password]).to include("is too long (maximum is 16 characters)")
    end

    it "requires a lowercase letter in the password" do
      password = "PASSWORD123"
      user = build(:user, password:, password_confirmation: password)

      expect(user).not_to be_valid
      expect(user.errors[:password]).to include("must include lowercase letters, uppercase letters, and numbers")
    end

    it "requires an uppercase letter in the password" do
      password = "password123"
      user = build(:user, password:, password_confirmation: password)

      expect(user).not_to be_valid
      expect(user.errors[:password]).to include("must include lowercase letters, uppercase letters, and numbers")
    end

    it "requires a number in the password" do
      password = "PasswordOnly"
      user = build(:user, password:, password_confirmation: password)

      expect(user).not_to be_valid
      expect(user.errors[:password]).to include("must include lowercase letters, uppercase letters, and numbers")
    end
  end

  describe "normalization" do
    it "strips and downcases email before validation" do
      user = build(:user, email: "  MEMBER@Example.COM  ")

      user.valid?

      expect(user.email).to eq("member@example.com")
    end
  end
end
