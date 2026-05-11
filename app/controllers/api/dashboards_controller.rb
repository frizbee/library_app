class Api::DashboardsController < ApplicationController
  before_action :authenticate_user!

  def show
    dashboard = if current_user.librarian?
                  LibrarianDashboardQuery.new.call
                else
                  MemberDashboardQuery.new(current_user).call
                end

    render json: dashboard
  end
end
