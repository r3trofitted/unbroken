$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "unbroken"

require "minitest/autorun"
require "minitest/reporters"
Minitest::Reporters.use! Minitest::Reporters::DefaultReporter.new

class Unbroken::TestCase < Minitest::Test
  def teardown
    Unbroken.reset_config!
    super
  end
end
