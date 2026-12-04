module Admin
  class SettingsController < BaseController
    def show
      @dislike_threshold = Setting.dislike_threshold
    end

    def update
      Setting.set("dislike_threshold", params[:dislike_threshold].to_i)
      redirect_to admin_settings_path, notice: "Setări salvate."
    end
  end
end
