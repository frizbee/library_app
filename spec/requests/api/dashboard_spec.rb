require "rails_helper"

RSpec.describe "Api::Dashboard", type: :request do
  let(:headers) { { "ACCEPT" => "application/json" } }

  describe "GET /api/dashboard" do
    it "requires authentication" do
      get api_dashboard_path, headers: headers

      expect(response).to have_http_status(:unauthorized)
    end

    it "returns a member dashboard with only the current member's active borrowings" do
      member = create(:user)
      other_member = create(:user)
      borrowing = create(:borrowing, user: member, due_date: 3.days.from_now)
      create(:borrowing, user: member, returned_at: Time.current)
      create(:borrowing, user: other_member)

      sign_in member
      get api_dashboard_path, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["role"]).to eq("member")
      expect(response.parsed_body["borrowings"]).to contain_exactly(
        hash_including(
          "id" => borrowing.id,
          "due_date" => borrowing.due_date.as_json,
          "returned_at" => nil,
          "overdue" => false,
          "book" => hash_including("id" => borrowing.book.id, "title" => borrowing.book.title)
        )
      )
    end

    it "returns overdue books for a member" do
      member = create(:user)
      overdue_borrowing = create(:borrowing, user: member, borrowed_at: 3.weeks.ago, due_date: 1.week.ago)
      create(:borrowing, user: member, due_date: 1.week.from_now)

      sign_in member
      get api_dashboard_path, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["overdue_books"]).to contain_exactly(
        hash_including(
          "id" => overdue_borrowing.id,
          "due_date" => overdue_borrowing.due_date.as_json,
          "book" => hash_including("id" => overdue_borrowing.book.id, "title" => overdue_borrowing.book.title)
        )
      )
    end

    it "returns a librarian dashboard with stats and overdue members" do
      librarian = create(:user, :librarian)
      overdue_member = create(:user, email: "overdue@example.com")
      create(:book)
      due_today_borrowing = create(:borrowing, book: create(:book, title: "Due Today Book"), borrowed_at: Time.zone.now - 1.hour, due_date: Time.zone.now + 1.hour)
      overdue_borrowing = create(:borrowing, user: overdue_member, book: create(:book, title: "Overdue Book"), borrowed_at: 3.weeks.ago, due_date: 1.week.ago)
      create(:borrowing, returned_at: Time.current)

      sign_in librarian
      get api_dashboard_path, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["role"]).to eq("librarian")
      expect(response.parsed_body["stats"]).to include(
        "total_books" => Book.count,
        "total_borrowed_books" => 2,
        "books_due_today" => 1
      )
      expect(response.parsed_body["overdue_members"]).to contain_exactly(
        hash_including(
          "id" => overdue_member.id,
          "email" => "overdue@example.com",
          "overdue_books" => contain_exactly(
            hash_including(
              "id" => overdue_borrowing.book.id,
              "title" => overdue_borrowing.book.title,
              "due_date" => overdue_borrowing.due_date.as_json
            )
          )
        )
      )
      expect(response.parsed_body["overdue_members"].to_s).not_to include(due_today_borrowing.book.title)
    end

    it "returns active borrowings with the member who borrowed each book for a librarian" do
      librarian = create(:user, :librarian)
      member = create(:user, email: "borrower@example.com")
      active_borrowing = create(:borrowing, user: member, book: create(:book, title: "Borrowed Book"), borrowed_at: 1.day.ago, due_date: 1.week.from_now)
      returned_borrowing = create(:borrowing, user: member, book: create(:book, title: "Returned Book"), returned_at: Time.current)

      sign_in librarian
      get api_dashboard_path, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["active_borrowings"]).to contain_exactly(
        hash_including(
          "id" => active_borrowing.id,
          "user" => hash_including(
            "id" => member.id,
            "email" => "borrower@example.com"
          ),
          "book" => hash_including(
            "id" => active_borrowing.book.id,
            "title" => "Borrowed Book",
            "author" => active_borrowing.book.author,
            "isbn" => active_borrowing.book.isbn
          ),
          "borrowed_at" => active_borrowing.borrowed_at.as_json,
          "due_date" => active_borrowing.due_date.as_json,
          "returned_at" => nil,
          "overdue" => false
        )
      )
      expect(response.parsed_body["active_borrowings"].to_s).not_to include(returned_borrowing.book.title)
    end

    it "removes a returned book from the librarian active borrowings dashboard" do
      librarian = create(:user, :librarian)
      member = create(:user)
      borrowing = create(:borrowing, user: member, book: create(:book, total_copies: 1))

      sign_in librarian
      patch return_api_borrowing_path(borrowing), headers: headers
      get api_dashboard_path, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body["active_borrowings"]).to be_empty
      expect(borrowing.book.reload.available_copies).to eq(1)
    end
  end
end
