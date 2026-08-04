require "test_helper"
require "unbroken/archetype"

module Unbroken
  class ArchetypeTest < TestCase
    def test_valid_attribute_value_with_a_key_attribute
      archetype = Archetype.new(name: :roughneck, key_attribute: :strength)

      assert archetype.valid_attribute_value?(:strength, 5)
      assert archetype.valid_attribute_value?(:agility, 4)
      refute archetype.valid_attribute_value?(:agility, 5)
    end

    def test_valid_attribute_value_without_a_key_attribute
      archetype = Archetype.new(name: :minstrel)

      assert archetype.valid_attribute_value?(:strength, 5)
      assert archetype.valid_attribute_value?(:agility, 5)
    end

    def test_valid_attribute_value_within_bounds
      archetype = Archetype.new(name: :minstrel)

      assert archetype.valid_attribute_value?(:strength, 2)
      refute archetype.valid_attribute_value?(:strength, 1)
      refute archetype.valid_attribute_value?(:strength, 6)
    end

    def test_valid_attribute_value_with_a_configured_minimum
      Unbroken.configure { it.minimum_attribute_value = 1 }
      archetype = Archetype.new(name: :minstrel)

      assert archetype.valid_attribute_value?(:strength, 1)
    end

    def test_valid_skill_level
      archetype = Archetype.new(name: :stalker, skills: [:mobility, :marksmanship])

      assert archetype.valid_skill_level?(:mobility, 3)
      refute archetype.valid_skill_level?(:mobility, 4)
      assert archetype.valid_skill_level?(:stealth, 1)
      refute archetype.valid_skill_level?(:stealth, 2)
    end
  end
end
