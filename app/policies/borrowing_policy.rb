class BorrowingPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    owner? || librarian?
  end

  def create?
    user&.member?
  end

  def return?
    librarian?
  end

  private

  def owner?
    user.present? && record.user_id == user.id
  end

  def librarian?
    user&.librarian?
  end
end
