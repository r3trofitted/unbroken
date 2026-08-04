require "test_helper"
require "unbroken/character_creation"
require "unbroken/archetype"

module Unbroken
  class CharacterCreation::ArchetypeStepTest < TestCase
    def setup
      @roughneck = Archetype.new(name: :roughneck)
      @minstrel  = Archetype.new(name: :minstrel)

      Unbroken.configure do
        it.archetypes = [@roughneck, @minstrel]
      end

      @character_creation = CharacterCreation.new
    end

    def test_no_choose_archetype_step_if_no_archetypes
      assert_equal :archetype, CharacterCreation.new.steps.first

      Unbroken.reset_config!
      refute_includes CharacterCreation.new.steps, :archetype
    end

    def test_choose_archetype
      @character_creation.choose_archetype(@minstrel)

      assert_equal @minstrel, @character_creation.chosen_archetype
    end

    def test_choose_invalid_archetype
      assert_raises(ArgumentError) do
        @character_creation.choose_archetype(Archetype.new(name: :does_not_exist))
      end
    end

    def test_choose_archetype_when_it_is_not_the_current_step
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes strength: 4, agility: 4, wits: 4, empathy: 2

      assert_raises CharacterCreation::StepOutOfOrderError do
        @character_creation.choose_archetype @minstrel
      end
    end
  end
end
