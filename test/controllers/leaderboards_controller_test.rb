require "test_helper"

class LeaderboardsControllerTest < ActionDispatch::IntegrationTest
  setup do
    LogEntry.delete_all
    
    # Player 1: Two score entries (Total: 1500)
    LogEntry.create!(event: "SCORE", timestamp: 1.day.ago, extra_fields: { player_id: "p1", points: 1000 })
    LogEntry.create!(event: "SCORE", timestamp: 1.hour.ago, extra_fields: { player_id: "p1", points: 500 })

    # Player 2: One score entry (Total: 1200)
    LogEntry.create!(event: "SCORE", timestamp: 1.day.ago, extra_fields: { player_id: "p2", points: 1200 })
  end

  test "GET /leaderboard returns players ranked by total points" do
    get leaderboard_url
    assert_response :success
    
    json = JSON.parse(response.body)
    
    assert_equal "p1", json[0]["_id"], "P1 should be first with 1500 points"
    assert_equal 1500, json[0]["total_points"]
    
    assert_equal "p2", json[1]["_id"], "P2 should be second with 1200 points"
    assert_equal 1200, json[1]["total_points"]
  end
end