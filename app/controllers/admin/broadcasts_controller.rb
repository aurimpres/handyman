module Admin
  # Compose and send a site-update announcement to every user opted in to the
  # "Noutăți" category. Sending is a deliberate two-step flow (compose → preview
  # → deliver) and is hardened against accidental/abusive mass mailing:
  #   • admin-only (BaseController#require_admin) + CSRF (form_with)
  #   • header-injection guard (CR/LF stripped from the subject)
  #   • length caps on subject/body
  #   • rate limit on the actual dispatch
  class BroadcastsController < BaseController
    MAX_SUBJECT = 150
    MAX_BODY    = 5_000

    # Even a logged-in admin (or a compromised session / runaway script) can't
    # fire more than a couple of broadcasts per 5 minutes. Keyed by admin user id
    # (not IP) so it holds behind a shared proxy / Cloudflare and can't be
    # sidestepped via a spoofed X-Forwarded-For.
    rate_limit to: 2, within: 5.minutes, only: :deliver,
               by: -> { current_user&.id },
               with: -> { redirect_to admin_broadcast_path, alert: "Prea multe anunțuri într-un timp scurt. Încearcă din nou în câteva minute." }

    def show
      @recipient_count = recipient_count
    end

    # Step 1 → renders a confirmation page; never sends.
    def preview
      assign_message
      if message_invalid?
        @recipient_count = recipient_count
        flash.now[:alert] = @error
        return render :show, status: :unprocessable_entity
      end
      @recipient_count = recipient_count
      render :preview
    end

    # Step 2 → actually enqueues the broadcast. Re-validates (never trust that the
    # preview step ran) before dispatching.
    def deliver
      assign_message
      if message_invalid?
        @recipient_count = recipient_count
        flash.now[:alert] = @error
        return render :show, status: :unprocessable_entity
      end

      AnnouncementBroadcastJob.perform_later(@subject, @body)
      redirect_to admin_broadcast_path, notice: "Anunț trimis către #{recipient_count} utilizatori."
    end

    private

    def assign_message
      # Strip CR/LF from the subject to prevent email header injection.
      @subject = params[:subject].to_s.gsub(/[\r\n]+/, " ").strip
      @body    = params[:body].to_s.strip
    end

    def message_invalid?
      @error =
        if @subject.blank? || @body.blank?
          "Completează subiectul și mesajul."
        elsif @subject.length > MAX_SUBJECT
          "Subiectul e prea lung (max #{MAX_SUBJECT} caractere)."
        elsif @body.length > MAX_BODY
          "Mesajul e prea lung (max #{MAX_BODY} caractere)."
        end
      @error.present?
    end

    def recipient_count
      User.notifiable_updates.count
    end
  end
end
