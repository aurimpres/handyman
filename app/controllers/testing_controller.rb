class TestingController < ApplicationController
  before_action :ensure_development

  def set_credits
    if current_user
      current_user.update!(credits: params[:amount].to_i)
    end
    redirect_back_or_to root_path
  end

  def set_free_used
    session[:free_analyses_used] = params[:amount].to_i
    redirect_back_or_to root_path
  end

  def login_as_test_user
    credits = params[:credits].to_i
    user = User.find_or_create_by!(email_address: "test@handyman.dev") do |u|
      u.password = "password123"
    end
    user.update!(credits: credits)
    start_new_session_for user
    redirect_back_or_to root_path
  end

  def logout
    terminate_session
    redirect_back_or_to root_path
  end

  def reset_free
    session[:free_analyses_used] = 0
    redirect_back_or_to root_path
  end

  private

  def ensure_development
    head :forbidden unless Rails.env.development?
  end
end
