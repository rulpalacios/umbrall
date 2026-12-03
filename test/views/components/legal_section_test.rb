require "test_helper"

class LegalSectionComponentTest < ActionView::TestCase
  def test_renders_the_title_as_a_second_level_heading
    render(layout: "components/legal_section", locals: { title: "Precio" }) { "Umbrall es gratuito." }

    assert_select "section h2", "Precio"
  end

  def test_renders_its_content
    render(layout: "components/legal_section", locals: { title: "Precio" }) { "Umbrall es gratuito." }

    assert_includes rendered, "Umbrall es gratuito."
  end

  def test_requires_a_title
    assert_raises(ActionView::Template::Error) do
      render(layout: "components/legal_section", locals: {}) { "" }
    end
  end
end
