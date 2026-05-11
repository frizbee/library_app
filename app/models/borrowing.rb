class Borrowing < ApplicationRecord
  belongs_to :user
  belongs_to :book

  scope :active, -> { where(returned_at: nil) }
  scope :returned, -> { where.not(returned_at: nil) }
  scope :overdue, -> { active.where("due_date < ?", Time.current) }

  validates :borrowed_at, presence: true
  validates :due_date, presence: true
  validate :due_date_after_borrowed_at
  validate :user_is_member
  validate :no_duplicate_active_borrowing

  def active?
    returned_at.nil?
  end

  def overdue?
    active? && due_date.present? && due_date < Time.current
  end

  private

  def due_date_after_borrowed_at
    return if borrowed_at.blank? || due_date.blank?
    return if due_date > borrowed_at

    errors.add(:due_date, "must be after borrowed at")
  end

  def user_is_member
    return if user.blank? || user.member?

    errors.add(:user, "must be a member")
  end

  def no_duplicate_active_borrowing
    return if user_id.blank? || book_id.blank? || returned_at.present?

    duplicate = self.class.active.where(user_id:, book_id:)
    duplicate = duplicate.where.not(id:) if persisted?

    return unless duplicate.exists?

    errors.add(:book, "is already actively borrowed by this user")
  end
end
