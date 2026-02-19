class LogEntry
  include Mongoid::Document
  include Mongoid::Timestamps

  field :timestamp,     type: Time
  field :origin,        type: String
  field :event,         type: String
  field :extra_fields,  type: Hash

  index({ origin: 1, event: 1, timestamp: -1 })
  index({ "extra_fields.id": 1, timestamp: -1 })
end
