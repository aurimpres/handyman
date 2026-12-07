module Admin
  class UsersController < BaseController
    before_action :set_user, only: %i[edit update destroy reset_two_factor]

    def index
      @users = User.order(created_at: :desc)
    end

    def edit; end

    def update
      if demoting_self?
        redirect_to edit_admin_user_path(@user),
                    alert: "Nu îți poți retrage propriul rol de administrator."
      elsif @user.update(user_params)
        redirect_to admin_users_path, notice: "Utilizator actualizat."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @user == current_user
        redirect_to admin_users_path, alert: "Nu îți poți șterge propriul cont."
      else
        @user.destroy
        redirect_to admin_users_path, notice: "Utilizator șters."
      end
    end

    # Backstop for a user locked out of 2FA (e.g. lost email + recovery codes).
    # Clears every factor and remembered device; an admin resetting their own
    # TOTP will be forced to set it up again on next login.
    def reset_two_factor
      @user.disable_totp!
      @user.update!(email_otp_enabled: false)
      @user.recovery_codes.delete_all
      @user.trusted_devices.delete_all
      redirect_to edit_admin_user_path(@user), notice: "Verificarea în doi pași a fost resetată."
    end

    private

    def set_user
      @user = User.find(params[:id])
    end

    def user_params
      params.require(:user).permit(:admin, :credits)
    end

    # Block an admin from removing their own admin rights (lockout guard).
    def demoting_self?
      @user == current_user && user_params.key?(:admin) &&
        !ActiveModel::Type::Boolean.new.cast(user_params[:admin])
    end
  end
end
