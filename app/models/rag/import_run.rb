module Rag
  class ImportRun < ApplicationRecord
    belongs_to :source, optional: true
    enum :status, { pending: "pending", running: "running", completed: "completed", failed: "failed" },
         validate: true
  end
end
