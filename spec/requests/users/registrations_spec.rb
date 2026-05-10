require "rails_helper"

RSpec.describe "Users::Registrations", type: :request do
  describe "POST /users" do
    let(:headers) { { "ACCEPT" => "application/json" } }

    it "registers a user with valid credentials" do
      expect do
        post user_registration_path,
             params: {
               user: {
                 email: "reader@example.com",
                 password: "Password123",
                 password_confirmation: "Password123"
               }
             },
             headers: headers
      end.to change(User, :count).by(1)

      user = User.find_by!(email: "reader@example.com")

      expect(response).to have_http_status(:created)
      expect(response.parsed_body).to eq(
        "message" => "Registered successfully",
        "user" => {
          "id" => user.id,
          "email" => "reader@example.com",
          "role" => "member"
        }
      )
      expect(user).to be_member
    end

    it "does not register a user with invalid credentials" do
      expect do
        post user_registration_path,
             params: {
               user: {
                 email: "invalid-email",
                 password: "password",
                 password_confirmation: "password"
               }
             },
             headers: headers
      end.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to include("email", "password")
    end
  end
end
