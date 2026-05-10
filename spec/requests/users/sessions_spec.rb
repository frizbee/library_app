require "rails_helper"

RSpec.describe "Users::Sessions", type: :request do
  let(:headers) { { "ACCEPT" => "application/json" } }

  describe "POST /users/sign_in" do
    it "logs in a user with valid credentials" do
      user = create(:user, email: "member@example.com", password: "Password123", password_confirmation: "Password123")

      post user_session_path,
           params: {
             user: {
               email: "member@example.com",
               password: "Password123"
             }
           },
           headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body).to eq(
        "message" => "Logged in successfully",
        "user" => {
          "id" => user.id,
          "email" => "member@example.com",
          "role" => "member"
        }
      )
    end

    it "does not log in with invalid credentials" do
      create(:user, email: "member@example.com", password: "Password123", password_confirmation: "Password123")

      post user_session_path,
           params: {
             user: {
               email: "member@example.com",
               password: "Wrong123"
             }
           },
           headers: headers

      expect(response).to have_http_status(:unauthorized)
      expect(response.parsed_body).to eq("error" => "Invalid email or password")
    end
  end

  describe "DELETE /users/sign_out" do
    it "logs out the current user" do
      user = create(:user)

      sign_in user
      delete destroy_user_session_path, headers: headers

      expect(response).to have_http_status(:success)
      expect(response.parsed_body).to eq("message" => "Logged out successfully")
    end
  end
end
