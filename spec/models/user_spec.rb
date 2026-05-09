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
  end
end
