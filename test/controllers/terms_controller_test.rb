require "test_helper"

class TermsControllerTest < ActionDispatch::IntegrationTest
  def test_routes_the_spanish_path_to_show
    assert_recognizes({ controller: "terms", action: "show" }, "/terminos")
    assert_equal "/terminos", terms_path
  end

  def test_shows_the_terms_of_use
    get terms_path

    assert_response :success
    assert_select "title", "Términos de uso · Umbrall"
    assert_select "h1", "Términos de uso"
    assert_select "h2", text: "No sustituye atención profesional"
  end

  def test_links_to_the_crisis_line_and_account_deletion_email
    get terms_path

    assert_select "a[href='tel:8009112000']"
    assert_select "a[href=?]", "mailto:palacios.raul02@gmail.com"
  end
end
