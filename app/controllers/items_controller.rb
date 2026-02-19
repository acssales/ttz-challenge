class ItemsController < ApplicationController
  def top
    @top_items = LogEntry.collection.aggregate([
      { "$match": {
        "event": "ITEM_PICKUP",
        "extra_fields.item": { "$exists": true }
      } },
      { "$group": {
          "_id": "$extra_fields.item",
          "total_quantity": { "$sum": "$extra_fields.qty" }
      } },
      { "$sort": { "total_quantity": -1 } },
      { "$limit": 50 }
    ])

    render json: @top_items
  end
end
