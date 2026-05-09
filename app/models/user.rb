class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, {
    member: 0,
    librarian: 1
  }

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email,
            presence: true,
            uniqueness: { case_sensitive: false },
            length: { maximum: 255 },
            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { in: 8..16 }, allow_blank: true
  validate :password_complexity

  private

  def password_complexity
    return if password.blank?
    return if password.match?(/\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d)/)

    errors.add(:password, "must include lowercase letters, uppercase letters, and numbers")
  end
end
