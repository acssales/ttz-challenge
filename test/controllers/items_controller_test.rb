require "test_helper"

class ItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    LogEntry.delete_all
    
    LogEntry.create!(event: "ITEM_PICKUP", extra_fields: { item: "iron_sword", qty: 7 })
    LogEntry.create!(event: "ITEM_PICKUP", extra_fields: { item: "iron_sword", qty: 2 })
    LogEntry.create!(event: "ITEM_PICKUP", extra_fields: { item: "health_potion", qty: 5 })
  end

  test "GET /items/top sums the qty field correctly" do
    get items_top_url
    assert_response :success
    
    json = JSON.parse(response.body)
    
    # iron_sword total should be 7 + 2 = 9
    assert_equal "iron_sword", json[0]["_id"]
    assert_equal 9, json[0]["total_quantity"]
    
    # health_potion should be 5
    assert_equal "health_potion", json[1]["_id"]
    assert_equal 5, json[1]["total_quantity"]
  end
end