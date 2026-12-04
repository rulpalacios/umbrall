require "test_helper"

module Admin
  class UsersControllerTest < ActionDispatch::IntegrationTest
    def test_uses_a_spanish_path
      assert_equal "/admin/usuarios", admin_users_path
    end

    def test_requires_sign_in
      get admin_users_path

      assert_redirected_to new_session_path
    end

    def test_is_hidden_from_users_who_are_not_admins
      sign_in_as users(:brenda)

      get admin_users_path

      assert_response :not_found
    end

    def test_lists_name_email_and_registration_date
      sign_in_as users(:raul)

      get admin_users_path

      assert_response :success
      assert_select "title", "Usuarios · Umbrall"
      assert_select "li", text: /Brenda.*brenda@example\.com.*4 dic 2026/m
      assert_select "li", text: /Raúl Palacios.*raul@example\.com.*3 dic 2026/m
    end

    def test_lists_the_newest_users_first
      sign_in_as users(:raul)

      get admin_users_path

      names = css_select("li [data-name]").map { |node| node.text.strip }
      assert_equal [ "Brenda", "Raúl Palacios" ], names
    end

    def test_shows_how_many_users_there_are
      sign_in_as users(:raul)

      get admin_users_path

      assert_select "p", text: "2 usuarios registrados"
    end

    def test_a_user_without_name_or_email_still_shows
      User.create!(name: nil, email: nil, created_at: Time.zone.parse("2026-12-05 10:00"))
      sign_in_as users(:raul)

      get admin_users_path

      assert_select "li", text: /Sin nombre.*Sin correo.*5 dic 2026/m
    end
  end
end
