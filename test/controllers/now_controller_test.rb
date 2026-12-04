require "test_helper"

class NowControllerTest < ActionDispatch::IntegrationTest
  def test_requires_sign_in
    get now_path

    assert_redirected_to new_session_path
  end

  def test_uses_a_spanish_path
    assert_equal "/ahora", now_path
  end

  def test_first_asks_how_you_arrive
    sign_in_as users(:raul)

    get now_path

    assert_response :success
    assert_select "title", "Ahora · Umbrall"
    assert_select "h1", text: /Estás aquí\./
    assert_select "p", text: "¿Cómo te sientes? No tiene que ser exacto."
    assert_select "[role=list] a", 6
    assert_select "a[href=?]", now_path(animo: "cansado"), text: "Cansado"
  end

  def test_then_asks_for_time_acknowledging_the_mood
    sign_in_as users(:raul)

    get now_path(animo: "cansado")

    assert_select "p", text: "Tu cuerpo te está hablando. Escuchémoslo."
    assert_select "h1", "¿Cuánto tiempo quieres regalarte?"
    assert_select "[role=list] a", 3
    assert_select "a[href=?]", now_path(animo: "cansado", minutos: 5), text: /5 min/
  end

  def test_time_step_goes_back_to_moods
    sign_in_as users(:raul)

    get now_path(animo: "cansado")

    assert_select "a[href=?]", now_path, text: "Volver"
  end

  def test_an_unknown_mood_starts_over
    sign_in_as users(:raul)

    get now_path(animo: "feliz")

    assert_response :success
    assert_select "h1", text: /Estás aquí\./
  end

  def test_finally_shows_what_could_help
    sign_in_as users(:raul)

    get now_path(animo: "cansado", minutos: 5)

    assert_select "p", text: "5 minutos para ti."
    assert_select "h1", "Esto podría acompañarte"
    assert_select ".card", count: 1, text: /Descanso consciente/
    assert_select "[role=list] li", 2
  end

  def test_options_step_goes_back_to_time
    sign_in_as users(:raul)

    get now_path(animo: "cansado", minutos: 5)

    assert_select "a[href=?]", now_path(animo: "cansado"), text: "Volver"
  end

  def test_a_length_that_is_not_offered_asks_for_time_again
    sign_in_as users(:raul)

    get now_path(animo: "cansado", minutos: 7)

    assert_select "h1", "¿Cuánto tiempo quieres regalarte?"
  end

  def test_a_playable_practice_links_to_the_player
    sign_in_as users(:raul)

    get now_path(animo: "cansado", minutos: 5)

    assert_select "a.card[href=?]", playback_path(animo: "cansado", minutos: 5), text: /Descanso consciente/
  end

  def test_a_practice_without_a_recording_is_not_a_link
    sign_in_as users(:raul)

    get now_path(animo: "inquieto", minutos: 5)

    assert_select ".card", text: /Soltar la tensión/
    assert_select "a.card", count: 0
  end

  def test_uses_the_ground_color_for_the_browser_bars
    sign_in_as users(:raul)

    get now_path

    assert_select "html.bg-ground"
    assert_select "meta[name=theme-color][content=?]", "#F6F4F1"
  end
end
