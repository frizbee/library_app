class BooksSearchQuery
  SEARCH_COLUMNS = %w[title author isbn genre].freeze

  def initialize(relation = Book.all, query = nil)
    @relation = relation
    @query = query.to_s.strip
  end

  def call
    return relation if query.blank?

    relation.where(search_clause, *search_values)
  end

  private

  attr_reader :relation, :query

  def search_clause
    SEARCH_COLUMNS.map { |column| "#{column} ILIKE ?" }.join(" OR ")
  end

  def search_values
    pattern = "%#{ActiveRecord::Base.sanitize_sql_like(query)}%"

    Array.new(SEARCH_COLUMNS.size, pattern)
  end
end
