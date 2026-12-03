class Duration < Data.define(:minutes, :label)
  ALL = [
    new(minutes: 3, label: "un respiro"),
    new(minutes: 5, label: "lo justo"),
    new(minutes: 10, label: "sin prisa")
  ].freeze

  def self.all = ALL

  def self.find(minutes) = ALL.find { |duration| duration.minutes.to_s == minutes.to_s }
end
