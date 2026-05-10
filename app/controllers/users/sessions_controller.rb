# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  # before_action :configure_sign_in_params, only: [:create]

  # GET /resource/sign_in
  # def new
  #   super
  # end

  # POST /resource/sign_in
  def create
    user = warden.authenticate(scope: resource_name)

    if user
      sign_in(resource_name, user)
      render json: {
        message: "Logged in successfully",
        user: {
          id: user.id,
          email: user.email,
          role: user.role
        }
      }
    else
      render json: { error: "Invalid email or password" }, status: :unauthorized
    end
  end

  # DELETE /resource/sign_out
  def destroy
    sign_out(resource_name)

    render json: { message: "Logged out successfully" }
  end

  # protected

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_sign_in_params
  #   devise_parameter_sanitizer.permit(:sign_in, keys: [:attribute])
  # end
end
