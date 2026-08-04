require "test_helper"
require "unbroken/character_creation"
require "unbroken/archetype"

module Unbroken
  class CharacterCreation::HealthAndResolveTest < TestCase
    def setup
      @roughneck = Archetype.new(name: :roughneck, key_attribute: :strength)

      Unbroken.configure do
        it.variant    = :dice_pool
        it.archetypes = [@roughneck]
      end

      @character_creation = CharacterCreation.new
    end

    def test_health_and_resolve
      @character_creation.choose_archetype @roughneck

      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)

      assert_equal 5, @character_creation.health
      assert_equal 4, @character_creation.resolve
    end

    def test_health_and_resolve_with_just_health
      Unbroken.configure { it.vitality_system = :just_health }
      @character_creation.choose_archetype @roughneck

      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)

      assert_equal 5, @character_creation.health
      assert_nil @character_creation.resolve
    end

    def test_health_and_resolve_with_attribute_damage
      Unbroken.configure { it.vitality_system = :attribute_damage }
      @character_creation.choose_archetype @roughneck

      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)

      assert_nil @character_creation.health
      assert_nil @character_creation.resolve
    end

    def test_health_and_resolve_with_conditions
      Unbroken.configure { it.vitality_system = :conditions }
      @character_creation.choose_archetype @roughneck

      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)

      assert_nil @character_creation.health
      assert_nil @character_creation.resolve
    end
  end

  class CharacterCreation::StepDiceHealthAndResolveTest < TestCase
    def setup
      @roughneck = Archetype.new(name: :roughneck)

      Unbroken.configure do
        it.variant    = :step_dice
        it.archetypes = [@roughneck]
      end

      @character_creation = CharacterCreation.new
    end

    def test_health_and_resolve
      @character_creation.choose_archetype @roughneck

      @character_creation.determine_attributes(strength: "B", agility: "B", wits: "B", empathy: "C")

      assert_equal 5, @character_creation.health
      assert_equal 5, @character_creation.resolve
    end
  end
end
