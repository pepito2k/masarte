require "test_helper"

class ReadOnlyUsersTest < ActionDispatch::IntegrationTest
  setup do
    @editor = User.create!(email_address: "editor@example.com", password: "secreto123", role: "editor")
    @reader = User.create!(email_address: "lector@example.com", password: "secreto123", role: "lector")
    @client = Client.create!(name: "Almacén de prueba")
  end

  def sign_in(user)
    post session_path, params: { email_address: user.email_address, password: "secreto123" }
  end

  test "un lector puede ver las pantallas" do
    sign_in @reader
    [ root_path, clients_path, client_path(@client), orders_path, payments_path, products_path, reports_path, medals_path, more_path ].each do |path|
      get path
      assert_response :success, path
    end
  end

  test "un lector no ve los botones para cambiar datos" do
    sign_in @reader
    get client_path(@client)
    assert_select "a[href='#{edit_client_path(@client)}']", count: 0
    assert_select "a[href^='#{new_order_path}']", count: 0
  end

  test "un lector no puede abrir formularios ni guardar cambios" do
    sign_in @reader
    get new_client_path
    assert_redirected_to root_path
    get edit_client_path(@client)
    assert_redirected_to root_path
    get stock_path
    assert_redirected_to root_path

    assert_no_difference -> { Client.count } do
      post clients_path, params: { client: { name: "Nuevo" } }
    end
    patch client_path(@client), params: { client: { name: "Cambiado" } }
    assert_equal "Almacén de prueba", @client.reload.name
    assert_no_difference -> { Client.count } do
      delete client_path(@client)
    end
    patch settings_path, params: { daily_goal: "1000" }
    assert_nil Setting[:daily_goal].presence
  end

  test "un lector puede cambiar su contraseña pero no su rol ni a otros" do
    sign_in @reader
    patch user_path(@reader), params: { user: { name: "Lectora", role: "editor" } }
    @reader.reload
    assert_equal "Lectora", @reader.name
    assert @reader.read_only?

    patch user_path(@editor), params: { user: { role: "lector" } }
    assert_not @editor.reload.read_only?
  end

  test "un lector puede cerrar sesión" do
    sign_in @reader
    delete session_path
    get root_path
    assert_redirected_to new_session_path
  end

  test "un editor crea un usuario de solo lectura y no puede cambiar su propio rol" do
    sign_in @editor
    post users_path, params: { user: { email_address: "nuevo@example.com", password: "secreto123", role: "lector" } }
    assert User.find_by(email_address: "nuevo@example.com").read_only?

    patch user_path(@editor), params: { user: { role: "lector" } }
    assert_not @editor.reload.read_only?

    post clients_path, params: { client: { name: "Nuevo" } }
    assert Client.exists?(name: "Nuevo")
  end
end
