require "test_helper"
require "unbroken/character_creation"
require "unbroken/archetype"

module Unbroken
  class CharacterCreation::PersonalityStepTest < TestCase
    def setup
      @roughneck = Archetype.new(name: :roughneck, key_attribute: :strength, skills: %i[force melee stamina],
                                 specialties: %i[tough true_grit])

      Unbroken.configure do
        it.variant    = :dice_pool
        it.archetypes = [@roughneck]
      end

      @character_creation = CharacterCreation.new
    end

    def test_determine_personality
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)
      @character_creation.determine_skills(force: 3, melee: 3, stamina: 3, stealth: 1)
      @character_creation.choose_specialty(:tough)

      @character_creation.determine_personality(pride: "Nothing has ever knocked me down", buddy: "Sielle")

      assert_equal "Sielle", @character_creation.personality[:buddy]
      assert_equal :gear, @character_creation.current_step
    end

    def test_determine_personality_when_it_is_not_the_current_step
      assert_raises CharacterCreation::StepOutOfOrderError do
        @character_creation.determine_personality(pride: "Nothing has ever knocked me down")
      end
    end
  end
end
