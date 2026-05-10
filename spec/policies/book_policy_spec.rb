require "rails_helper"

RSpec.describe BookPolicy do
  subject(:policy) { described_class.new(user, book) }

  let(:book) { build(:book) }

  context "with no user" do
    let(:user) { nil }

    it "denies every action" do
      expect(policy).not_to be_index
      expect(policy).not_to be_show
      expect(policy).not_to be_create
      expect(policy).not_to be_update
      expect(policy).not_to be_destroy
    end
  end

  context "with a member" do
    let(:user) { build(:user) }

    it "allows viewing books" do
      expect(policy).to be_index
      expect(policy).to be_show
    end

    it "denies book management" do
      expect(policy).not_to be_create
      expect(policy).not_to be_update
      expect(policy).not_to be_destroy
    end
  end

  context "with a librarian" do
    let(:user) { build(:user, :librarian) }

    it "allows full CRUD access" do
      expect(policy).to be_index
      expect(policy).to be_show
      expect(policy).to be_create
      expect(policy).to be_update
      expect(policy).to be_destroy
    end
  end
end
