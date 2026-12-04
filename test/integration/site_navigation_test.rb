require "test_helper"

class SiteNavigationTest < ActionDispatch::IntegrationTest
  def test_every_page_links_to_the_legal_pages_in_the_footer
    [ root_path, privacy_path, terms_path, contact_path ].each do |path|
      get path

      assert_select "footer a[href=?]", privacy_path, text: "Privacidad"
      assert_select "footer a[href=?]", terms_path, text: "Términos"
      assert_select "footer a[href=?]", contact_path, text: "Contacto"
    end
  end

  def test_footer_marks_the_current_page
    get terms_path

    assert_select "footer a[aria-current=page]", count: 1, text: "Términos"
  end

  def test_footer_marks_nothing_on_the_home_page
    get root_path

    assert_select "footer a[aria-current]", count: 0
  end

  def test_logo_links_home_from_every_page
    [ privacy_path, terms_path, contact_path ].each do |path|
      get path

      assert_select "header a[href=?]", root_path, text: "umbrall"
    end
  end

  def test_unknown_page_is_not_found
    get "/no-existe"

    assert_response :not_found
  end

  def test_every_page_opts_in_to_view_transitions
    [ root_path, privacy_path, terms_path, contact_path ].each do |path|
      get path

      assert_select "meta[name=view-transition][content=same-origin]"
    end
  end
end
