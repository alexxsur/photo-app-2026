class PaymentPlan
  CATALOG = {
    "premium" => { name: "Premium", amount_cents: 1_000 },
    "amaze" => { name: "Amaze", amount_cents: 2_000 }
  }.freeze

  attr_reader :key, :name, :amount_cents

  def initialize(key, attributes)
    @key = key
    @name = attributes.fetch(:name)
    @amount_cents = attributes.fetch(:amount_cents)
  end

  def self.find(key)
    attributes = CATALOG[key.to_s]
    new(key.to_s, attributes) if attributes
  end

  def self.options
    CATALOG.map { |key, attributes| [ "#{attributes.fetch(:name)} — $#{attributes.fetch(:amount_cents) / 100} one-time", key ] }
  end
end
