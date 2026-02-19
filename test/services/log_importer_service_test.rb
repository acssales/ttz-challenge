require "test_helper"
require "tempfile"

class LogImporterServiceTest < ActiveSupport::TestCase
  setup do
    # Clear the collection before each test to ensure a clean slate
    LogEntry.delete_all

    # Create a dummy log file
    @log_content = <<~LOG
      2025-08-04 14:00:53 [COMBAT] BOSS_DEFEAT boss_name=ShadowDragon gold=801
      2025-08-04 14:00:54 [CHAT] MESSAGE player_id=p2 message="Respawning now"
      2025-08-04 14:05:59 [INFO] PLAYER_JOIN id=p6 name=Frank level=39
    LOG

    @temp_log = Tempfile.new([ "test_log", ".log" ])
    @temp_log.write(@log_content)
    @temp_log.rewind
  end

  teardown do
    @temp_log.close
    @temp_log.unlink
  end

  test "should parse and import logs into MongoDB" do
    assert_difference "LogEntry.count", 3 do
      LogImporterService.new(@temp_log.path).call
    end

    # Verify a specific record (Combat)
    combat_log = LogEntry.find_by(event: "BOSS_DEFEAT")
    assert_equal "COMBAT", combat_log.origin
    assert_equal "ShadowDragon", combat_log.extra_fields["boss_name"]
    assert_equal 801, combat_log.extra_fields["gold"]
    assert_equal Time.zone.parse("2025-08-04 14:00:53"), combat_log.timestamp

    # Verify a record with quotes (Chat)
    chat_log = LogEntry.find_by(event: "MESSAGE")
    assert_equal "Respawning now", chat_log.extra_fields["message"]
    assert_equal "p2", chat_log.extra_fields["player_id"]
  end

  test "should ignore lines that do not match the pattern" do
    bad_log = Tempfile.new("bad_log")
    bad_log.write("NOT_A_DATE [BAD] DATA\n")
    bad_log.write("2025-08-04 14:00:53 [COMBAT] BOSS_DEFEAT gold=10\n")
    bad_log.rewind

    assert_difference "LogEntry.count", 1 do
      LogImporterService.new(bad_log.path).call
    end
  ensure
    bad_log.close
    bad_log.unlink
  end

  test "should keep quoted numbers as strings" do
    log_line = '2025-08-04 14:00:54 [CHAT] MESSAGE player_id=p123 message="801"'

    importer = LogImporterService.new("fake.log")
    extra_data = importer.send(:parse_extra_data, 'player_id=p123 message="801"')

    assert_kind_of String, extra_data["player_id"]
    assert_equal "p123", extra_data["player_id"]

    assert_kind_of String, extra_data["message"]
    assert_equal "801", extra_data["message"]
  end

  test "should parse coordinates into arrays" do
    log_line = "2025-08-04 14:06:46 [GAME] PLAYER_RESPAWN player_id=p6 location=(101,67) hp=100"

    importer = LogImporterService.new("fake.log")
    extra_data = importer.send(:parse_extra_data, "player_id=p6 location=(101,67) hp=100")

    assert_kind_of Array, extra_data["location"]
    assert_equal [ 101, 67 ], extra_data["location"]
    assert_equal 100, extra_data["hp"]
  end
end
