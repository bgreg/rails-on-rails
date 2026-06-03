class StatusController < ApplicationController
  def show
    render json: Rag::Health.snapshot
  end
end
