require 'comicbook_source/opds'
require 'fileutils'
require 'tmpdir'
require 'webmock/rspec'
require_relative 'support/fixture_catalog'

# Paths in spec/fixtures
module FixtureHelpers
  def fixture_path name
    path = File.join __dir__, 'fixtures', name
    return path if File.exist? path

    raise "Fixture not found: #{name}"
  end
end

RSpec.configure do |config|
  config.include FixtureHelpers

  # Every request is answered by the fixture catalog; none reaches the network
  config.before do
    catalog = FixtureCatalog.new fixtures_directory: File.join(__dir__, 'fixtures')

    stub_request(:any, /.*/).to_return { catalog.answer it }
  end

  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = '.rspec_status'

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
