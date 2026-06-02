class StatusController < ApplicationController
  def show
    render json: Rag::Health.checks
  end
end
