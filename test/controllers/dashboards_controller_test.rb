# test/controllers/dashboards_controller_test.rb
require "test_helper"

class DashboardsControllerTest < ActionDispatch::IntegrationTest
  test "GET /dashboard returns aggregated metrics for the time range" do
    # Create an event inside the range
    LogEntry.create!(timestamp: 1.hour.ago, event: "SCORE", extra_fields: { player_id: "p1", points: 100 })
    LogEntry.create!(timestamp: 2.hours.ago, event: "BOSS_DEFEAT", extra_fields: { boss_name: "Dragon" })

    # Create an event OUTSIDE the range
    LogEntry.create!(timestamp: 10.days.ago, event: "SCORE", extra_fields: { player_id: "p1", points: 999 })

    get dashboard_url
    assert_response :success
    
    json = JSON.parse(response.body)
    assert_equal 100, json["total_score"], "Should only count points from the last 24 hours"
    assert_equal "Dragon", json["bosses"][0]["_id"]
  end
end