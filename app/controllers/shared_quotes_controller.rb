# Versión del presupuesto para compartir con el cliente: no pide usuario, se entra con el link secreto.
class SharedQuotesController < ApplicationController
  allow_unauthenticated_access
  skip_before_action :forbid_changes_for_readers

  def show
    @quote = Quote.find_by!(token: params[:token])
    @items = @quote.items.includes(:product).sort_by { |i| [ i.product.category.to_s, i.product.position, i.product.name ] }
    @phones = Setting.order_phones
    resume_session
    render layout: "print"
  end
end
