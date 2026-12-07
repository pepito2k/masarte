class SettingsController < ApplicationController
  def edit
    @order_phones = Setting[:order_phones]
  end

  def update
    Setting[:order_phones] = params[:order_phones]
    redirect_to more_path, notice: "Ajustes guardados."
  end
end
