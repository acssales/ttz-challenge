require "test_helper"

class LogEntryTest < ActiveSupport::TestCase
  test "should create and find a log entry" do
    entry = LogEntry.create!(
      origin: "[CHAT]",
      event: "MESSAGE",
      extra_fields: { "player_id" => "p2", "message" => "Respawning now" }
    )

    assert entry.persisted?, "LogEntry was not saved to MongoDB"
    assert_not_nil entry.created_at, "Timestamps (created_at) were not generated"

    # Find newly created entry
    found = LogEntry.find_by(event: "MESSAGE")
    assert_equal "[CHAT]", found.origin
    assert_equal "p2", found.extra_fields["player_id"]
    assert_equal "Respawning now", found.extra_fields["message"]
  end

  test "should handle non-text types in extra_fields" do
    LogEntry.create!(
      origin: "[GAME]",
      event: "ITEM_PICKUP",
      extra_fields: {
        "player_id" => "p2",
        "item" => "health_potion",
        "qty" => 5,
        "location" => [ 177, 76 ]
      }
    )

    found = LogEntry.where(event: "ITEM_PICKUP").first
    assert_kind_of Array, found.extra_fields["location"]
    assert_includes found.extra_fields["location"], 177
  end

  test "indexes are correctly defined" do
    indexes = LogEntry.index_specifications.map { |spec| spec.key }

    assert_includes indexes, { origin: 1, event: 1, timestamp: -1 }, "Compound index missing"
    assert_includes indexes, { "extra_fields.player_id": 1, timestamp: -1 }, "Extrafields.player_id index missing"
    assert_includes indexes, { "extra_fields.victim_id": 1 }, "victim_id index missing"
    assert_includes indexes, { "extra_fields.killer_id": 1 }, "kiler_id index missing"
    assert_includes indexes, { "extra_fields.defeated_by": 1 }, "defeated_by index missing"
  end
end
