require 'rails_helper'

RSpec.describe User, type: :model do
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
end
