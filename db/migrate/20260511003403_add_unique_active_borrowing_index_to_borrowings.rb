class AddUniqueActiveBorrowingIndexToBorrowings < ActiveRecord::Migration[8.1]
  def change
    add_index :borrowings,
              [:user_id, :book_id],
              unique: true,
              where: "returned_at IS NULL",
              name: "index_active_borrowings_on_user_and_book"
  end
end
