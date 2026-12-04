require "test_helper"

class PlaybackControllerTest < ActionDispatch::IntegrationTest
  def test_requires_sign_in
    get playback_path(animo: "cansado", minutos: 5)

    assert_redirected_to new_session_path
  end

  def test_uses_a_spanish_path
    assert_equal "/escuchar", playback_path
  end

  def test_plays_the_recording_for_the_chosen_length
    sign_in_as users(:raul)

    get playback_path(animo: "cansado", minutos: 5)

    assert_response :success
    assert_select "title", "Descanso consciente · Umbrall"
    assert_select "audio[src=?][preload=metadata]", "https://audio.example.test/Tired/5min/Cansado%20-%205.mp3"
  end

  def test_each_length_plays_its_own_recording
    sign_in_as users(:raul)

    { 3 => "Tired/3min/Cansado%20-%203.mp3", 10 => "Tired/10min/Cansado%20-%2010.mp3" }.each do |minutes, path|
      get playback_path(animo: "cansado", minutos: minutes)

      assert_select "audio[src=?]", "https://audio.example.test/#{path}"
    end
  end

  def test_starts_waiting_for_a_tap
    sign_in_as users(:raul)

    get playback_path(animo: "cansado", minutos: 5)

    assert_select "button[data-action~='player#toggle']", text: /Cuando quieras, toca\./
    assert_select "button span", text: "5 minutos · con voz guiada"
    assert_select "[role=progressbar]"
  end

  def test_shows_the_practice_title_and_a_way_out
    sign_in_as users(:raul)

    get playback_path(animo: "cansado", minutos: 5)

    assert_select "p", text: "Descanso consciente"
    assert_select "a[href=?]", now_path(animo: "cansado", minutos: 5), text: "Salir"
  end

  def test_has_no_background_sound_option
    sign_in_as users(:raul)

    get playback_path(animo: "cansado", minutos: 5)

    assert_no_match(/Lluvia/, response.body)
  end

  def test_a_practice_without_a_recording_goes_back_to_the_options
    sign_in_as users(:raul)

    get playback_path(animo: "inquieto", minutos: 5)

    assert_redirected_to now_path(animo: "inquieto", minutos: 5)
  end

  def test_a_length_that_is_not_offered_goes_back
    sign_in_as users(:raul)

    get playback_path(animo: "cansado", minutos: 7)

    assert_redirected_to now_path(animo: "cansado", minutos: 7)
  end

  def test_an_unknown_mood_goes_back
    sign_in_as users(:raul)

    get playback_path(animo: "feliz", minutos: 5)

    assert_redirected_to now_path(animo: "feliz", minutos: 5)
  end

  def test_sends_the_script_lines_to_the_player
    sign_in_as users(:raul)

    get playback_path(animo: "cansado", minutos: 3)

    cues = JSON.parse(css_select("main").first["data-player-cues-value"])
    assert_equal "Hola.", cues.first["text"]
    assert_equal "Gracias por darte este momento.", cues.last["text"]
    assert_in_delta 91.79, cues.last["at"], 0.01
    assert_equal "93.96", css_select("main").first["data-player-script-seconds-value"]
  end

  def test_paints_the_browser_bars_with_the_page_color
    sign_in_as users(:raul)

    get playback_path(animo: "cansado", minutos: 5)

    assert_select "html.bg-mist"
    assert_select "meta[name=theme-color][content=?]", "#EFE9F6"
  end
end
