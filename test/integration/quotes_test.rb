require "test_helper"

class QuotesFlowTest < ActionDispatch::IntegrationTest
  setup do
    @editor = User.create!(email_address: "editor@example.com", password: "secreto123", role: "editor")
    @reader = User.create!(email_address: "lector@example.com", password: "secreto123", role: "lector")
    @product = Product.create!(name: "Pan de prueba", price: 100, unit: Product::UNITS.keys.first)
  end

  def sign_in(user)
    post session_path, params: { email_address: user.email_address, password: "secreto123" }
  end

  def create_quote
    post quotes_path, params: { quote: {
      prospect_name: "Café Nuevo", prospect_phone: "094 123 456", issued_on: Date.current, discount_value: "",
      items_attributes: { "0" => { product_id: @product.id, quantity: "5", bonus_quantity: "1", unit_price: "90" } }
    } }
    Quote.last
  end

  test "un editor arma un presupuesto, lo comparte y lo pasa a pedido creando el cliente" do
    sign_in @editor
    get new_quote_path
    assert_response :success

    quote = create_quote
    assert_redirected_to quote_path(quote)
    assert_equal 450, quote.total

    get quote_path(quote)
    assert_response :success
    assert_select "a[href*='wa.me/59894123456']"

    post convert_quote_path(quote), params: { client_id: "nuevo", delivery_date: Date.tomorrow }
    order = quote.reload.order
    assert_redirected_to order_path(order)
    assert_equal "Café Nuevo", order.client.name
    assert_equal quote.client, order.client
  end

  test "el link compartido se ve sin usuario" do
    sign_in @editor
    quote = create_quote
    delete session_path

    get shared_quote_path(quote.token)
    assert_response :success
    assert_match "Café Nuevo", response.body
    get shared_quote_path("no-existe")
    assert_response :not_found
  end

  test "un lector ve presupuestos pero no puede crearlos ni pasarlos a pedido" do
    sign_in @editor
    quote = create_quote
    delete session_path

    sign_in @reader
    get quotes_path
    assert_response :success
    get quote_path(quote)
    assert_response :success
    assert_select "form[action='#{convert_quote_path(quote)}']", count: 0

    get new_quote_path
    assert_redirected_to root_path
    assert_no_difference -> { Order.count } do
      post convert_quote_path(quote), params: { client_id: "nuevo" }
    end
    assert_no_difference -> { Quote.count } do
      create_quote
    end
  end
end
