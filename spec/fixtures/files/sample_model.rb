module Billing
  class Invoice
    TAX_RATE = 0.07

    def total
      subtotal + tax
    end

    def self.create_for(account)
      new
    end

    private

    def tax
      subtotal * TAX_RATE
    end
  end
end
