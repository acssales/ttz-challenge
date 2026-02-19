class LeaderboardsController < ApplicationController
  def index
    @leaderboard = LogEntry.collection.aggregate([
      { "$match": { "event": "SCORE" } },
      { "$group": {
          "_id": "$extra_fields.player_id",
          "total_points": { "$sum": "$extra_fields.points" }
      } },
      { "$sort": { "total_points": -1 } },
      { "$limit": 10 }
    ])

    render json: @leaderboard
  end
end
