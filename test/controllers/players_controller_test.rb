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

  test "GET /players/:id/stats returns correct counts" do
    p_id = "p3"

    # Seed specific stats for p3
    LogEntry.create!(origin: "COMBAT", event: "DEATH", extra_fields: { victim_id: p_id })
    LogEntry.create!(origin: "COMBAT", event: "DEATH", extra_fields: { victim_id: p_id })
    LogEntry.create!(origin: "COMBAT", event: "BOSS_DEFEAT", extra_fields: { defeated_by: p_id, gold: 500 })
    LogEntry.create!(origin: "GAME", event: "QUEST_START", extra_fields: { player_id: p_id })

    # Seed noise for another player (should NOT be counted)
    LogEntry.create!(origin: "COMBAT", event: "DEATH", extra_fields: { player_id: "p1" })

    get stats_player_url(p_id)
    assert_response :success

    json = JSON.parse(response.body)
    assert_equal 2, json["deaths"]
    assert_equal 1, json["boss_kills"]
    assert_equal 500, json["total_gold_earned"]
    assert_equal 1, json["quests_started"]
  end

  test "PvP combat correctly attributes kills and deaths" do
    player_a = "p1"
    player_b = "p2"

    # SPlayer B kills Player A
    LogEntry.create!(
      origin: "COMBAT",
      event: "DEATH",
      extra_fields: { victim_id: player_a, killer_id: player_b, method: "sword" }
    )

    # Check Victim Stats (Player A)
    get stats_player_url(player_a)
    json_a = JSON.parse(response.body)
    assert_equal 1, json_a["deaths"], "Player A should have 1 death"
    assert_equal 0, json_a["kills"], "Player A should have 0 kills"

    # Check Killer Stats (Player B)
    get stats_player_url(player_b)
    json_b = JSON.parse(response.body)
    assert_equal 0, json_b["deaths"], "Player B should have 0 deaths"
    assert_equal 1, json_b["kills"], "Player B should have 1 kill"
  end
end
