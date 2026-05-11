require "rails_helper"

RSpec.describe "Api::Borrowings", type: :request do
  let(:member) { create(:user) }
  let(:other_member) { create(:user) }
  let(:librarian) { create(:user, :librarian) }
  let(:headers) { { "ACCEPT" => "application/json" } }

  describe "GET /api/borrowings" do
    it "requires authentication" do
      get api_borrowings_path, headers: headers

      expect(response).to have_http_status(:unauthorized)
    end

    it "allows a member to list only their borrowings" do
      borrowing = create(:borrowing, user: member)
      create(:borrowing, user: other_member)

      sign_in member
      get api_borrowings_path, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body).to contain_exactly(hash_including("id" => borrowing.id))
    end

    it "allows a librarian to list all borrowings" do
      first_borrowing = create(:borrowing, user: member)
      second_borrowing = create(:borrowing, user: other_member)

      sign_in librarian
      get api_borrowings_path, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body).to include(hash_including("id" => first_borrowing.id), hash_including("id" => second_borrowing.id))
    end
  end

  describe "GET /api/borrowings/:id" do
    it "requires authentication" do
      borrowing = create(:borrowing)

      get api_borrowing_path(borrowing), headers: headers

      expect(response).to have_http_status(:unauthorized)
    end

    it "allows the owner to view a borrowing" do
      borrowing = create(:borrowing, user: member)

      sign_in member
      get api_borrowing_path(borrowing), headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body).to include(
        "id" => borrowing.id,
        "borrowed_at" => borrowing.borrowed_at.as_json,
        "due_date" => borrowing.due_date.as_json,
        "returned_at" => nil
      )
      expect(response.parsed_body["book"]).to include("id" => borrowing.book.id, "title" => borrowing.book.title)
    end

    it "prevents another member from viewing a borrowing" do
      borrowing = create(:borrowing, user: other_member)

      sign_in member
      get api_borrowing_path(borrowing), headers: headers
      expect(response).to have_http_status(:forbidden)
    end

    it "allows a librarian to view a borrowing" do
      borrowing = create(:borrowing, user: member)

      sign_in librarian
      get api_borrowing_path(borrowing), headers: headers
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /api/borrowings" do
    it "requires authentication" do
      book = create(:book)

      expect do
        post api_borrowings_path, params: { borrowing: { book_id: book.id } }, headers: headers
      end.not_to change(Borrowing, :count)

      expect(response).to have_http_status(:unauthorized)
    end

    it "allows a member to borrow an available book" do
      book = create(:book, total_copies: 1)

      sign_in member

      expect do
        post api_borrowings_path, params: { borrowing: { book_id: book.id } }, headers: headers
      end.to change(Borrowing, :count).by(1)
        .and change { book.reload.available_copies }.from(1).to(0)

      borrowing = Borrowing.last
      expect(response).to have_http_status(:created)
      expect(response.parsed_body).to include("id" => borrowing.id, "returned_at" => nil)
      expect(response.parsed_body["book"]).to include("id" => book.id, "title" => book.title)
      expect(borrowing.user).to eq(member)
      expect(borrowing.due_date).to be_within(1.second).of(borrowing.borrowed_at + 2.weeks)
    end

    it "prevents a librarian from borrowing a book" do
      book = create(:book)

      sign_in librarian

      expect do
        post api_borrowings_path, params: { borrowing: { book_id: book.id } }, headers: headers
      end.not_to change(Borrowing, :count)

      expect(response).to have_http_status(:forbidden)
    end

    it "prevents borrowing an unavailable book" do
      book = create(:book, total_copies: 1)
      create(:borrowing, book:)

      sign_in member

      expect do
        post api_borrowings_path, params: { borrowing: { book_id: book.id } }, headers: headers
      end.not_to change(Borrowing, :count)

      expect(response).to have_http_status(:conflict)
      expect(response.parsed_body["errors"]).to include("Book is not available")
    end

    it "prevents borrowing a book with zero copies" do
      book = create(:book, total_copies: 0)

      sign_in member

      expect do
        post api_borrowings_path, params: { borrowing: { book_id: book.id } }, headers: headers
      end.not_to change(Borrowing, :count)

      expect(response).to have_http_status(:conflict)
      expect(response.parsed_body["errors"]).to include("Book is not available")
    end

    it "allows multiple users to borrow the same book until copies are depleted" do
      book = create(:book, total_copies: 2)

      sign_in member
      post api_borrowings_path, params: { borrowing: { book_id: book.id } }, headers: headers
      sign_out member

      sign_in other_member
      post api_borrowings_path, params: { borrowing: { book_id: book.id } }, headers: headers

      expect(response).to have_http_status(:created)
      expect(book.reload.available_copies).to eq(0)
      expect(book).not_to be_available
    end

    it "prevents borrowing after multiple users deplete all copies" do
      book = create(:book, total_copies: 2)
      create(:borrowing, user: member, book:)
      create(:borrowing, user: other_member, book:)

      sign_in create(:user)

      expect do
        post api_borrowings_path, params: { borrowing: { book_id: book.id } }, headers: headers
      end.not_to change(Borrowing, :count)

      expect(response).to have_http_status(:conflict)
      expect(response.parsed_body["errors"]).to include("Book is not available")
    end

    it "prevents duplicate active borrowings by the same member" do
      book = create(:book, total_copies: 2)
      create(:borrowing, user: member, book:)

      sign_in member

      expect do
        post api_borrowings_path, params: { borrowing: { book_id: book.id } }, headers: headers
      end.not_to change(Borrowing, :count)

      expect(response).to have_http_status(:conflict)
      expect(response.parsed_body["errors"]).to include("Book is already actively borrowed by this user")
    end

    it "allows borrowing the same book after the previous borrowing is returned" do
      book = create(:book, total_copies: 1)
      create(:borrowing, user: member, book:, returned_at: Time.current)

      sign_in member

      expect do
        post api_borrowings_path, params: { borrowing: { book_id: book.id } }, headers: headers
      end.to change(Borrowing, :count).by(1)
        .and change { book.reload.available_copies }.from(1).to(0)

      expect(response).to have_http_status(:created)
    end

    it "returns not found for a missing book" do
      sign_in member

      post api_borrowings_path, params: { borrowing: { book_id: 0 } }, headers: headers
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /api/borrowings/:id/return" do
    it "requires authentication" do
      borrowing = create(:borrowing)

      patch return_api_borrowing_path(borrowing), headers: headers
      expect(response).to have_http_status(:unauthorized)
    end

    it "prevents a member from returning a book" do
      borrowing = create(:borrowing, user: member)

      sign_in member
      patch return_api_borrowing_path(borrowing), headers: headers

      expect(response).to have_http_status(:forbidden)
      expect(borrowing.reload.returned_at).to be_nil
    end

    it "allows a librarian to return a book" do
      borrowing = create(:borrowing, user: member)

      sign_in librarian
      patch return_api_borrowing_path(borrowing), headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["returned_at"]).to be_present
      expect(borrowing.reload.returned_at).to be_present
    end

    it "returning a book increases available copies" do
      book = create(:book, total_copies: 1)
      borrowing = create(:borrowing, user: member, book:)

      expect(book.reload.available_copies).to eq(0)

      sign_in librarian

      expect do
        patch return_api_borrowing_path(borrowing), headers: headers
      end.to change { book.reload.available_copies }.from(0).to(1)

      expect(response).to have_http_status(:success)
    end
  end
end
