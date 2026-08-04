require "unbroken/version"
require "unbroken/configuration"
require "unbroken/character_creation"

require "forwardable"

module Unbroken
  class << self
    extend Forwardable

    def_delegators :config, :variant, :archetypes, :attribute_points, :minimum_attribute_value, :vitality_system,
                   :skills, :skill_points, :specialties

    def config
      @config || reset_config!
    end

    def reset_config!
      @config = Configuration.new
    end

    def configure
      yield config
    end
  end
end
