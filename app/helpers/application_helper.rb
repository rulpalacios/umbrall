module ApplicationHelper
  # Browser chrome follows the page: iOS 26 Safari tints its bars with the <html>
  # background, other browsers read theme-color. Keep the colors in sync with @theme.
  PAGE_THEMES = {
    "ground" => { background: "bg-ground", color: "#F6F4F1" },
    "mist" => { background: "bg-mist", color: "#EFE9F6" }
  }.freeze

  MONTHS = %w[ene feb mar abr may jun jul ago sep oct nov dic].freeze

  # "4 dic 2026", in the app's time zone.
  def registered_on(time)
    local = time.in_time_zone
    "#{local.day} #{MONTHS[local.month - 1]} #{local.year}"
  end

  def contact_email
    "palacios.raul02@gmail.com"
  end

  def page_background_class = page_theme.fetch(:background)

  def page_theme_color = page_theme.fetch(:color)

  private
    def page_theme
      PAGE_THEMES.fetch("#{content_for(:page_theme).presence || "ground"}")
    end
end
