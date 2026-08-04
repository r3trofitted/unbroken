module Unbroken
  class Archetype
    attr_reader :name, :skills, :key_attribute, :specialties, :gear

    def initialize(name:, skills: [], key_attribute: nil, specialties: [], gear: [])
      @name, @skills, @key_attribute, @specialties, @gear = name, skills, key_attribute, specialties, gear
    end

    def valid_attribute_value?(attribute, value)
      maximum = key_attribute && key_attribute != attribute ? 4 : 5

      (Unbroken.minimum_attribute_value..maximum).cover?(value)
    end

    def valid_skill_level?(skill, level)
      maximum = skills.include?(skill) ? 3 : 1

      (0..maximum).cover?(level)
    end

    NONE = new(name: nil).freeze
  end
end
