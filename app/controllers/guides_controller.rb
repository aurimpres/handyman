class GuidesController < ApplicationController
  def index
    @guides = Guide.order(:title)
    @guides = @guides.by_category(params[:category]) if params[:category].present?
    @identify_enabled = PartIdentifier.configured?
  end

  def show
    @guide = Guide.find_by_slug!(params[:slug])
  end
end
