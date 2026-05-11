require "rails_helper"

RSpec.describe BorrowingPolicy do
  subject(:policy) { described_class.new(user, borrowing) }

  let(:owner) { build_stubbed(:user) }
  let(:borrowing) { build_stubbed(:borrowing, user: owner) }

  context "with no user" do
    let(:user) { nil }

    it "denies every action" do
      expect(policy).not_to be_index
      expect(policy).not_to be_show
      expect(policy).not_to be_create
      expect(policy).not_to be_return
    end
  end

  context "with a member owner" do
    let(:user) { owner }

    it "allows listing, showing own borrowing, and creating" do
      expect(policy).to be_index
      expect(policy).to be_show
      expect(policy).to be_create
    end

    it "denies returning books" do
      expect(policy).not_to be_return
    end
  end

  context "with another member" do
    let(:user) { build_stubbed(:user) }

    it "allows listing and creating but denies showing another user's borrowing" do
      expect(policy).to be_index
      expect(policy).to be_create
      expect(policy).not_to be_show
    end
  end

  context "with a librarian" do
    let(:user) { build_stubbed(:user, :librarian) }

    it "allows listing, showing, and returning" do
      expect(policy).to be_index
      expect(policy).to be_show
      expect(policy).to be_return
    end

    it "denies creating borrowings" do
      expect(policy).not_to be_create
    end
  end
end
