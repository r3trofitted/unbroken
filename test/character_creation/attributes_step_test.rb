require "test_helper"
require "unbroken/character_creation"
require "unbroken/archetype"

module Unbroken
  class CharacterCreation::AttributesStepTest < TestCase
    def setup
      @roughneck = Archetype.new(name: :roughneck, key_attribute: :strength)
      @minstrel  = Archetype.new(name: :minstrel)

      Unbroken.configure do
        it.variant    = :dice_pool
        it.archetypes = [@roughneck, @minstrel]
      end

      @character_creation = CharacterCreation.new
    end

    def test_determine_attributes_partially_does_not_raise_or_advance_the_step
      @character_creation.choose_archetype @roughneck

      @character_creation.determine_attributes(strength: 4)

      assert_equal :attributes, @character_creation.current_step
    end

    def test_determine_attributes_accumulates_across_several_calls
      @character_creation.choose_archetype @roughneck

      @character_creation.determine_attributes(strength: 4)
      @character_creation.determine_attributes(agility: 3, wits: 3, empathy: 4)

      assert_equal :skills, @character_creation.current_step
    end

    def test_determine_attributes_overwrites_a_previously_assigned_value
      @character_creation.choose_archetype @roughneck

      @character_creation.determine_attributes(strength: 5)
      @character_creation.determine_attributes(strength: 4)

      assert_equal 4, @character_creation.attributes[:strength]
    end

    def test_determine_attributes_raises_when_complete_but_invalid
      Unbroken.configure { it.attribute_points = 12 }
      @character_creation.choose_archetype @roughneck

      error = assert_raises(CharacterCreation::InvalidAttributesError) do
        @character_creation.determine_attributes(strength: 4, agility: 4, wits: 4, empathy: 2)
      end
      assert_equal "attributes must total 12 points, got 14", error.message
    end

    def test_determine_attributes_allows_5_in_the_key_attribute
      @character_creation.choose_archetype @roughneck

      @character_creation.determine_attributes(strength: 5, agility: 3, wits: 3, empathy: 3)

      assert_equal :skills, @character_creation.current_step
    end

    def test_determine_attributes_caps_other_attributes_at_4
      @character_creation.choose_archetype @roughneck

      assert_raises CharacterCreation::InvalidAttributesError do
        @character_creation.determine_attributes(agility: 5)
      end
    end

    def test_determine_attributes_without_a_key_attribute
      @character_creation.choose_archetype @minstrel

      @character_creation.determine_attributes(strength: 5, agility: 3, wits: 3, empathy: 3)

      assert_equal :skills, @character_creation.current_step
    end

    def test_determine_attributes_after_the_step_is_complete
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: 4, agility: 3, wits: 3, empathy: 4)

      assert_raises CharacterCreation::StepOutOfOrderError do
        @character_creation.determine_attributes(strength: 3)
      end
    end

    def test_determine_attributes_when_it_is_not_the_current_step
      assert_raises CharacterCreation::StepOutOfOrderError do
        @character_creation.determine_attributes(strength: 4)
      end
    end
  end

  class CharacterCreation::StepDiceAttributesStepTest < TestCase
    def setup
      @roughneck = Archetype.new(name: :roughneck)

      Unbroken.configure do
        it.variant    = :step_dice
        it.archetypes = [@roughneck]
      end

      @character_creation = CharacterCreation.new
    end

    def test_determine_attributes
      @character_creation.choose_archetype @roughneck

      @character_creation.determine_attributes(strength: "B", agility: "B", wits: "B", empathy: "C")

      assert_equal :skills, @character_creation.current_step
    end

    def test_determine_attributes_when_complete_but_invalid
      @character_creation.choose_archetype @roughneck

      assert_raises(CharacterCreation::InvalidAttributesError) do
        @character_creation.determine_attributes(strength: "C", agility: "C", wits: "C", empathy: "C")
      end
    end
  end
end
