require "test_helper"

class ContactControllerTest < ActionDispatch::IntegrationTest
  def test_routes_the_spanish_path_to_show
    assert_recognizes({ controller: "contact", action: "show" }, "/contacto")
    assert_equal "/contacto", contact_path
  end

  def test_shows_the_contact_page
    get contact_path

    assert_response :success
    assert_select "title", "Contacto · Umbrall"
    assert_select "h1", "Hablemos"
  end

  def test_has_a_single_primary_action_to_email_us
    get contact_path

    assert_select "a.btn-pill", count: 1
    assert_select "a.btn-pill[href=?]", "mailto:palacios.raul02@gmail.com", text: "Escríbenos"
  end

  def test_links_to_the_crisis_line
    get contact_path

    assert_select "a[href='tel:8009112000']"
  end
end
