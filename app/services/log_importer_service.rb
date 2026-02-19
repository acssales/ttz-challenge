# app/services/log_importer_service.rb
class LogImporterService
  LOG_PATTERN = /
    ^(?<date>\d{4}-\d{2}-\d{2})       # Capture YYYY-MM-DD
    \s+                               # One or more spaces
    (?<time>\d{2}:\d{2}:\d{2})        # Capture HH:MM:SS
    \s+
    \[(?<origin>\w+)\]                # Capture word inside brackets
    \s+
    (?<event>\w+)                     # Capture the event word
    \s+
    (?<extra>.*)$                     # Capture everything else to the end
  /x

  def initialize(file_path)
    @file_path = file_path
    @batch_size = 5000
  end

  def call
    batch = []

    File.foreach(@file_path) do |line|
      match = line.match(LOG_PATTERN)
      next unless match

      batch << build_document(match)

      if batch.size >= @batch_size
        import_batch(batch)
        batch.clear
      end
    end

    import_batch(batch) unless batch.empty?
  end

  private

  def build_document(match)
    extra_data = parse_extra_data(match[:extra])

    if extra_data["id"]
      extra_data["player_id"] ||= extra_data.delete("id")
    end

    {
      timestamp:    Time.zone.parse("#{match[:date]} #{match[:time]}"),
      origin:       match[:origin],
      event:        match[:event],
      extra_fields: extra_data
    }
  end

 private

  def parse_extra_data(extra_string)
    extra_string.scan(/(?<key>\w+)=(?:(?<q>")(?<quoted_val>[^"]*)"|(?<unquoted_val>\S+))/).map do |match_array|
      key, quote, quoted_val, unquoted_val = match_array

      value = if quote.present?
        # It was wrapped in quotes, keep as String
        quoted_val
      else
        # It was a raw value, try to cast it (e.g., gold=801)
        cast_value(unquoted_val)
      end

      [ key, value ]
    end.to_h
  end

  def cast_value(value)
    case value
    when /^-?\d+$/            # Integer
      value.to_i
    when /^-?\d+\.\d+$/       # Float
      value.to_f
    when /^\((\d+),(\d+)\)$/  # Coordinate: (177,78)
      m = value.match(/^\((?<x>-?\d+),(?<y>-?\d+)\)$/)
      [ m[:x].to_i, m[:y].to_i ]
    else
      value                   # Keep as string
    end
  end

  def import_batch(batch)
    LogEntry.collection.insert_many(batch)
  end
end
