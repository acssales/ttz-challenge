namespace :logs do
  desc "Import a log file from a path"
  task :import, [ :file_path ] => :environment do |t, args|
    unless args[:file_path]
      puts "Please provide a file path: bin/rails logs:import[/path/to/file.log]"
      next
    end

    puts "Starting import of #{args[:file_path]}..."
    LogImporterService.new(args[:file_path]).call
    puts "Import complete!"
  end
end
