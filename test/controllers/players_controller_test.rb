require "test_helper"

class PlayersControllerTest < ActionDispatch::IntegrationTest
  setup do
    LogEntry.delete_all

    # Multiple entries for "p6" to ensure we only get the latest
    LogEntry.create!(
      timestamp: Time.zone.parse("2025-08-04 10:00:00"),
      origin: "INFO",
      event: "PLAYER_JOIN",
      extra_fields: { id: "p6", name: "Frank", level: 10, zone: "GreenFields" }
    )

    LogEntry.create!(
      timestamp: Time.zone.parse("2025-08-04 14:00:00"), # Newer entry
      origin: "INFO",
      event: "PLAYER_JOIN",
      extra_fields: { id: "p6", name: "Frank", level: 39, zone: "MysticLake" }
    )

    # Another player
    LogEntry.create!(
      timestamp: Time.zone.parse("2025-08-04 12:00:00"),
      origin: "INFO",
      event: "PLAYER_JOIN",
      extra_fields: { id: "p1", name: "Alice", level: 50, zone: "Volcano" }
    )

    # Not a PLAYER_JOIN event
    LogEntry.create!(
      timestamp: Time.zone.parse("2025-08-04 15:00:00"),
      origin: "COMBAT",
      event: "BOSS_DEFEAT",
      extra_fields: { id: "p6", boss: "Dragon" }
    )
  end

  test "GET /players returns a unique list of players with the latest data" do
    get players_url
    assert_response :success

    json_response = JSON.parse(response.body)

    # We expect exactly 2 players (p1 and p6)
    assert_equal 2, json_response.length

    # Verify Frank (p6) has the data from the LATEST log entry (level 39, not 10)
    frank = json_response.find { |p| p["_id"] == "p6" }
    assert_not_nil frank
    assert_equal "Frank", frank["name"]
    assert_equal 39, frank["last_level"]
    assert_equal "MysticLake", frank["last_zone"]

    # Verify Alice (p1)
    alice = json_response.find { |p| p["_id"] == "p1" }
    assert_equal "Alice", alice["name"]
    assert_equal 50, alice["last_level"]
  end

  test "GET /players is empty when no logs exist" do
    LogEntry.delete_all
    get players_url
    assert_response :success
    assert_equal [], JSON.parse(response.body)
  end
end
