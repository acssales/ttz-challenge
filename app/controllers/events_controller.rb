class EventsController < ApplicationController
  def index
    requested_limit = (params[:limit] || 50).to_i
    safe_limit = requested_limit.clamp(1, 100)
   
    @events = LogEntry.desc(:timestamp).limit(safe_limit)

    render json: @events
  end
end