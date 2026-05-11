class ReturnBookService
  Result = Struct.new(:success?, :borrowing, :errors, keyword_init: true)

  def self.call(borrowing:)
    new(borrowing:).call
  end

  def initialize(borrowing:)
    @borrowing = borrowing
  end

  def call
    borrowing.book.with_lock do
      borrowing.update!(returned_at: Time.current) if borrowing.active?
      success(borrowing)
    end
  rescue ActiveRecord::RecordInvalid => error
    failure(error.record.errors.full_messages, error.record)
  end

  private

  attr_reader :borrowing

  def success(borrowing)
    Result.new(success?: true, borrowing:, errors: [])
  end

  def failure(errors, borrowing = nil)
    Result.new(success?: false, borrowing:, errors:)
  end
end
