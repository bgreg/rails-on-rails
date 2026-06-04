module Rag
  module Import
    module Version
      def self.normalize(raw)
        digits = raw.to_s.scan(/\d+/).first(3)
        return nil if digits.empty?

        (digits + %w[0 0 0]).first(3).join(".")
      end
    end
  end
end
