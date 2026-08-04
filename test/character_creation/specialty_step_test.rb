require "test_helper"
require "unbroken/character_creation"
require "unbroken/archetype"

module Unbroken
  class CharacterCreation::SpecialtyStepTest < TestCase
    def setup
      @roughneck = Archetype.new(name: :roughneck, key_attribute: :strength, skills: %i[force melee stamina],
                                 specialties: %i[tough true_grit])
      @minstrel  = Archetype.new(name: :minstrel)

      Unbroken.configure do
        it.variant    = :dice_pool
        it.archetypes = [@roughneck, @minstrel]
      end

      @character_creation = CharacterCreation.new
    end

    def test_choose_specialty
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)
      @character_creation.determine_skills(force: 3, melee: 3, stamina: 3, stealth: 1)

      @character_creation.choose_specialty(:tough)

      assert_equal :tough, @character_creation.chosen_specialty
      assert_equal :personality, @character_creation.current_step
    end

    def test_choose_specialty_when_it_is_not_the_current_step
      assert_raises CharacterCreation::StepOutOfOrderError do
        @character_creation.choose_specialty(:tough)
      end
    end

    def test_choose_an_unknown_specialty
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)
      @character_creation.determine_skills(force: 3, melee: 3, stamina: 3, stealth: 1)

      assert_raises ArgumentError do
        @character_creation.choose_specialty(:juggling)
      end
    end

    def test_choose_specialty_outside_the_archetype
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)
      @character_creation.determine_skills(force: 3, melee: 3, stamina: 3, stealth: 1)

      assert_raises CharacterCreation::InvalidSpecialtyError do
        @character_creation.choose_specialty(:sniper)
      end
    end

    def test_choose_specialty_freely_when_the_archetype_has_none
      @character_creation.choose_archetype @minstrel
      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)
      @character_creation.determine_skills(force: 1, melee: 1, stamina: 1, marksmanship: 1, mobility: 1,
                                           stealth: 1, crafting: 1, observation: 1, survival: 1, healing: 1)

      @character_creation.choose_specialty(:sniper)

      assert_equal :sniper, @character_creation.chosen_specialty
    end
  end
end
