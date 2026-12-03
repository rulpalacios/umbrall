require "test_helper"

class SiteFooterComponentTest < ActionView::TestCase
  def test_links_to_the_legal_pages
    render "components/site_footer"

    assert_select "nav[aria-label=Legal] a", 3
    assert_select "a[href='/privacidad']", "Privacidad"
    assert_select "a[href='/terminos']", "Términos"
    assert_select "a[href='/contacto']", "Contacto"
  end

  def test_shows_the_current_year
    travel_to Date.new(2027, 1, 1) do
      render "components/site_footer"
    end

    assert_select "footer", text: /© 2027 Umbrall/
  end
end
