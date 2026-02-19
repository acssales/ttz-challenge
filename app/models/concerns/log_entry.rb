class LogEntry
  include Mongoid::Document
  include Mongoid::Timestamps

  field :timestamp,     type: Time
  field :origin,        type: String
  field :event,         type: String
  field :extra_fields,  type: Hash

  index({ origin: 1, event: 1, timestamp: -1 })
  index({ "extra_fields.player_id": 1, timestamp: -1  })
  index({ "extra_fields.victim_id": 1 })
  index({ "extra_fields.killer_id": 1 })
  index({ "extra_fields.defeated_by": 1 })  
  index({ event: 1, "extra_fields.points": -1 })
  index({ "extra_fields.player_id": 1, event: 1 })
  index({ timestamp: -1 })
  index({ event: 1, "extra_fields.item": 1, "extra_fields.qty": 1 })
end
