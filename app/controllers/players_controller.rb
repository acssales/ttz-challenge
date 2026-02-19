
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

  def stats
    player_id = params[:id]



    stats = LogEntry.collection.aggregate([
      { "$match": {
        "$or": [
          { "extra_fields.player_id": player_id },
          { "extra_fields.victim_id": player_id },
          { "extra_fields.killer_id": player_id },
          { "extra_fields.defeated_by": player_id }
        ]
      } },
      {
        "$facet": {
          "total_points": [
            { "$match": { "event": "SCORE" } },
            { "$group": { "_id": nil, "sum": { "$sum": "$extra_fields.points" } } }
          ],
          "total_xp": [
            { "$group": { "_id": nil, "sum": { "$sum": "$extra_fields.xp" } } }
          ],
          "deaths": [
            { "$match": { "event": "DEATH", "extra_fields.victim_id": player_id } },
            { "$count": "count" }
          ],
          "kills": [
            { "$match": { "event": "DEATH", "extra_fields.killer_id": player_id } },
            { "$count": "count" }
          ],
          "boss_kills": [
            { "$match": { "event": "BOSS_DEFEAT", "extra_fields.defeated_by": player_id } },
            { "$group": {
                "_id": nil,
                "count": { "$sum": 1 },
                "total_gold": { "$sum": "$extra_fields.gold" }
              }
            }
          ],
          "quests": [
            { "$match": { "event": "QUEST_START" } },
            { "$count": "count" }
          ]
        }
      }
    ]).first

    render json: format_stats(stats, player_id)
  end

  private

  def format_stats(stats, player_id)
    {
      player_id: player_id,
      score:             stats.dig("total_points", 0, "sum") || 0,
      total_xp:          stats.dig("total_xp", 0, "sum") || 0,
      kills:             stats.dig("kills", 0, "count")  || 0,
      deaths:            stats.dig("deaths", 0, "count") || 0,
      boss_kills:        stats.dig("boss_kills", 0, "count") || 0,
      total_gold_earned: stats.dig("boss_kills", 0, "total_gold") || 0,
      quests_started:    stats.dig("quests", 0, "count") || 0
    }
  end
end
