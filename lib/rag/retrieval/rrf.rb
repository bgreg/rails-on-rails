module Rag
  module Retrieval
    class RRF
      def self.fuse(rankings, k: 60)
        scores = Hash.new(0.0)
        rankings.each do |ranking|
          ranking.each_with_index do |id, idx|
            scores[id] += 1.0 / (k + idx + 1)
          end
        end
        scores.sort_by { |_id, score| -score }.map(&:first)
      end
    end
  end
end
