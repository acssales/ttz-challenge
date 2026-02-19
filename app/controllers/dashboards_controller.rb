class DashboardsController < ApplicationController
  def show
    start_time = params[:start_date] ? Time.zone.parse(params[:start_date]) : 24.hours.ago
    end_time   = params[:end_date]   ? Time.zone.parse(params[:end_date])   : Time.zone.now

    stats = LogEntry.collection.aggregate([
      { "$match": { "timestamp": { "$gte": start_time, "$lte": end_time } } },
      { "$facet": {
          "active_players": [
            { "$group": { "_id": "$extra_fields.player_id" } },
            { "$count": "count" }
          ],
          "cumulative_score": [
            { "$match": { "event": "SCORE" } },
            { "$group": { "_id": nil, "total": { "$sum": "$extra_fields.points" } } }
          ],
          "top_items": [
            { "$match": { "event": "ITEM_PICKUP" } },
            { "$group": { "_id": "$extra_fields.item", "qty": { "$sum": "$extra_fields.qty" } } },
            { "$sort": { "qty": -1 } }, { "$limit": 5 }
          ],
          "top_killers": [
            { "$match": { "event": "DEATH", "extra_fields.killer_id": { "$exists": true, "$ne": nil } } },
            { "$group": { "_id": "$extra_fields.killer_id", "count": { "$sum": 1 } } },
            { "$sort": { "count": -1 } }, { "$limit": 3 }
          ],
          "top_victims": [
            { "$match": { "event": "DEATH" } },
            { "$group": { "_id": "$extra_fields.victim_id", "count": { "$sum": 1 } } },
            { "$sort": { "count": -1 } }, { "$limit": 3 }
          ],
          "boss_summary": [
            { "$match": { "event": "BOSS_DEFEAT" } },
            { "$group": { "_id": "$extra_fields.boss_name", "times_defeated": { "$sum": 1 } } }
          ]
      }}
    ]).first

    render json: format_dashboard(stats, start_time, end_time)
  end

  private

  def format_dashboard(s, st, et)
    {
      interval: { start: st, end: et },
      active_players: s.dig("active_players", 0, "count") || 0,
      total_score:    s.dig("cumulative_score", 0, "total") || 0,
      top_items:      s["top_items"] || [],
      top_killers:    s["top_killers"] || [],
      top_victims:    s["top_victims"] || [],
      bosses:         s["boss_summary"] || []
    }
  end
end