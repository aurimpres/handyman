class HomeItemsController < ApplicationController
  before_action :require_authentication
  before_action :set_item, only: %i[edit update destroy]

  def index
    @items = current_user.home_items.includes(:maintenance_reminders).order(created_at: :desc)
  end

  def new
    @item = current_user.home_items.build
  end

  def create
    @item = current_user.home_items.build(item_params)
    if @item.save
      redirect_to home_items_path, notice: "Adăugat în Casa mea."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @item.update(item_params)
      redirect_to home_items_path, notice: "Actualizat."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @item.destroy
    redirect_to home_items_path, notice: "Șters din Casa mea."
  end

  private

  def set_item
    @item = current_user.home_items.find(params[:id])
  end

  def item_params
    params.require(:home_item).permit(:name, :category, :brand, :model, :notes, :installed_on, :last_maintenance_on)
  end
end
