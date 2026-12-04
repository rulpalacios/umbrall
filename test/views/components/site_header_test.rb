require "test_helper"

class SiteHeaderComponentTest < ActionView::TestCase
  def test_links_the_wordmark_home
    render "components/site_header"

    assert_select "header a[href='/']", text: "umbrall"
  end

  def test_signs_in_with_google_when_signed_out
    render "components/site_header"

    assert_select "header form[action='/auth/google_oauth2'] button", text: "Entrar"
  end

  def test_links_to_now_when_signed_in
    render "components/site_header", signed_in: true

    assert_select "header a[href='/ahora']", text: "Ahora"
    assert_select "header form", count: 0
  end

  def test_hides_the_decorative_arch_from_screen_readers
    render "components/site_header"

    assert_select "header .arch[aria-hidden=true]"
  end

  def test_merges_extra_classes
    render "components/site_header", class: "absolute"

    assert_select "header.absolute"
  end
end
