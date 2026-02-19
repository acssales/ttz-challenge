require "test_helper"

class EventsControllerTest < ActionDispatch::IntegrationTest
  setup do
    LogEntry.delete_all
    
    # Create 3 events at different times
    LogEntry.create!(timestamp: 10.minutes.ago, event: "OLD", origin: "SYSTEM")
    LogEntry.create!(timestamp: 5.minutes.ago,  event: "MED", origin: "SYSTEM")
    LogEntry.create!(timestamp: 1.minute.ago,   event: "NEW", origin: "SYSTEM")
  end

  test "GET /events returns latest events first" do
    get events_url(limit: 2)
    assert_response :success
    
    json = JSON.parse(response.body)
    
    assert_equal 2, json.length
    assert_equal "NEW", json[0]["event"], "The first event should be the most recent one"
    assert_equal "MED", json[1]["event"]
  end
end