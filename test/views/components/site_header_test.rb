require "test_helper"

class SiteHeaderComponentTest < ActionView::TestCase
  def test_links_the_wordmark_home
    render "components/site_header"

    assert_select "header a[href='/']", text: "umbrall"
  end

  def test_links_to_sign_in
    render "components/site_header"

    assert_select "header a[href='/sesion/nueva']", text: "Entrar"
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
