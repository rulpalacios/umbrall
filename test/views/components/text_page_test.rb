require "test_helper"

class TextPageComponentTest < ActionView::TestCase
  def test_renders_title_lead_and_content
    render(layout: "components/text_page", locals: { title: "Hablemos", lead: "Queremos saberlo." }) { "Contenido" }

    assert_select "main h1", "Hablemos"
    assert_select "main p", "Queremos saberlo."
    assert_includes rendered, "Contenido"
  end

  def test_requires_a_title
    assert_raises(ActionView::Template::Error) do
      render(layout: "components/text_page", locals: { lead: "Sin título" }) { "" }
    end
  end
end
