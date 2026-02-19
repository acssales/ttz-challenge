
class PlayersController < ApplicationController
  def index
    @players = LogEntry.collection.aggregate([
      { "$match": { "origin": "INFO", "event": "PLAYER_JOIN" } },
      { "$sort": { "timestamp": -1 } },
      { "$group": {
          "_id": "$extra_fields.id",
          "name": { "$first": "$extra_fields.name" },
          "last_level": { "$first": "$extra_fields.level" },
          "last_seen": { "$first": "$timestamp" },
          "last_zone": { "$first": "$extra_fields.zone" }
        }
      },
      { "$sort": { "name": 1 } } # Alphabetical order
    ])

    render json: @players
  end
end
