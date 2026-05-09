require 'rails_helper'

RSpec.describe "Api::Sessions", type: :request do
  describe "GET /api/session" do
    it "requires authentication" do
      get "/api/session", headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:unauthorized)
    end

    it "returns the current authenticated user" do
      user = create(:user, :librarian)

      sign_in user
      get "/api/session", headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:success)
      expect(response.parsed_body).to eq(
        "user" => {
          "id" => user.id,
          "email" => user.email,
          "role" => "librarian"
        }
      )
    end
  end
end
