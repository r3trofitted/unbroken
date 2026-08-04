require "test_helper"
require "unbroken/character_creation"
require "unbroken/archetype"

module Unbroken
  class CharacterCreation::GearStepTest < TestCase
    def setup
      @roughneck = Archetype.new(name: :roughneck, key_attribute: :strength, skills: %i[force melee stamina],
                                 specialties: %i[tough true_grit], gear: %i[crowbar rope flashlight])
      @minstrel  = Archetype.new(name: :minstrel)

      Unbroken.configure do
        it.variant    = :dice_pool
        it.archetypes = [@roughneck, @minstrel]
      end

      @character_creation = CharacterCreation.new
    end

    def test_pick_gear
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)
      @character_creation.determine_skills(force: 3, melee: 3, stamina: 3, stealth: 1)
      @character_creation.choose_specialty(:tough)
      @character_creation.determine_personality(pride: "Nothing has ever knocked me down")

      @character_creation.pick_gear(:crowbar, :rope)

      assert_equal [:crowbar, :rope], @character_creation.gear
      assert_equal :name, @character_creation.current_step
    end

    def test_pick_gear_when_it_is_not_the_current_step
      assert_raises CharacterCreation::StepOutOfOrderError do
        @character_creation.pick_gear(:crowbar)
      end
    end

    def test_pick_gear_outside_the_archetype
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)
      @character_creation.determine_skills(force: 3, melee: 3, stamina: 3, stealth: 1)
      @character_creation.choose_specialty(:tough)
      @character_creation.determine_personality(pride: "Nothing has ever knocked me down")

      assert_raises CharacterCreation::InvalidGearError do
        @character_creation.pick_gear(:crowbar, :bazooka)
      end
    end

    def test_pick_gear_freely_when_the_archetype_has_none
      @character_creation.choose_archetype @minstrel
      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)
      @character_creation.determine_skills(force: 1, melee: 1, stamina: 1, marksmanship: 1, mobility: 1,
                                           stealth: 1, crafting: 1, observation: 1, survival: 1, healing: 1)
      @character_creation.choose_specialty(:sniper)
      @character_creation.determine_personality(big_dream: "Sing before the king")

      @character_creation.pick_gear(:lute)

      assert_equal [:lute], @character_creation.gear
    end
  end
end
