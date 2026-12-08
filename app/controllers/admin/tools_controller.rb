module Admin
  class ToolsController < BaseController
    before_action :set_tool, only: %i[edit update]

    def index
      @tools = Tool.order(:name)
    end

    def edit; end

    def update
      attrs = tool_params
      converted = convert_affiliate_url(attrs)

      if @tool.update(attrs)
        notice = converted ? "Unealtă actualizată. Linkul a fost convertit în link afiliat Profitshare." : "Unealtă actualizată."
        redirect_to admin_tools_path, notice: notice
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def set_tool
      @tool = Tool.find(params[:id])
    end

    # Turn a pasted advertiser product URL into a Profitshare tracking link.
    # Mutates attrs in place; returns true if a conversion happened.
    def convert_affiliate_url(attrs)
      url = attrs[:affiliate_url]
      return false if url.blank? || !Profitshare.configured?

      link = Profitshare.new.affiliate_link(url, name: @tool.name)
      return false if link.blank? || link == url

      attrs[:affiliate_url] = link
      true
    end

    def tool_params
      params.require(:tool).permit(:name, :category, :description, :affiliate_url)
    end
  end
end
