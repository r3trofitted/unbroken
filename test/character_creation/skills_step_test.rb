require "test_helper"
require "unbroken/character_creation"
require "unbroken/archetype"

module Unbroken
  class CharacterCreation::SkillsStepTest < TestCase
    def setup
      @roughneck = Archetype.new(name: :roughneck, key_attribute: :strength, skills: %i[force melee stamina])

      Unbroken.configure do
        it.variant    = :dice_pool
        it.archetypes = [@roughneck]
      end

      @character_creation = CharacterCreation.new
    end

    def test_determine_skills_when_it_is_not_the_current_step
      assert_raises CharacterCreation::StepOutOfOrderError do
        @character_creation.determine_skills(stealth: 1)
      end
    end

    def test_determine_skills_accumulates_until_all_points_are_spent
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)

      @character_creation.determine_skills(force: 3, melee: 3)
      assert_equal :skills, @character_creation.current_step

      @character_creation.determine_skills(stamina: 3, stealth: 1)
      assert_equal :specialty, @character_creation.current_step
    end

    def test_determine_skills_with_an_unknown_skill
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)

      assert_raises ArgumentError do
        @character_creation.determine_skills(basket_weaving: 1)
      end
    end

    def test_determine_skills_above_the_archetype_cap
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)

      assert_raises CharacterCreation::InvalidSkillsError do
        @character_creation.determine_skills(stealth: 2)
      end
    end

    def test_determine_skills_overspending_the_points
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: 4, agility: 4, wits: 3, empathy: 3)

      assert_raises CharacterCreation::InvalidSkillsError do
        @character_creation.determine_skills(force: 3, melee: 3, stamina: 3, stealth: 1, survival: 1)
      end
    end
  end

  class CharacterCreation::StepDiceSkillsStepTest < TestCase
    def setup
      @roughneck = Archetype.new(name: :roughneck, skills: %i[force melee stamina])
      @minstrel  = Archetype.new(name: :minstrel)

      Unbroken.configure do
        it.variant    = :step_dice
        it.archetypes = [@roughneck, @minstrel]
      end

      @character_creation = CharacterCreation.new
    end

    def test_determine_skills_accumulates_until_the_quotas_are_met
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: "B", agility: "B", wits: "B", empathy: "C")

      @character_creation.determine_skills(force: "B", mobility: "C")
      assert_equal :skills, @character_creation.current_step

      @character_creation.determine_skills(stealth: "C", survival: "D", healing: "D", insight: "D")
      assert_equal :specialty, @character_creation.current_step
    end

    def test_determine_skills_with_an_invalid_level
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: "B", agility: "B", wits: "B", empathy: "C")

      assert_raises CharacterCreation::InvalidSkillsError do
        @character_creation.determine_skills(force: "A")
      end
    end

    def test_determine_skills_with_a_b_skill_outside_the_archetype
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: "B", agility: "B", wits: "B", empathy: "C")

      assert_raises CharacterCreation::InvalidSkillsError do
        @character_creation.determine_skills(mobility: "B")
      end
    end

    def test_determine_skills_with_a_free_b_skill_when_the_archetype_has_no_skills
      @character_creation.choose_archetype @minstrel
      @character_creation.determine_attributes(strength: "B", agility: "B", wits: "B", empathy: "C")

      @character_creation.determine_skills(mobility: "B")

      assert_equal "B", @character_creation.skills[:mobility]
    end

    def test_determine_skills_exceeding_a_quota
      @character_creation.choose_archetype @roughneck
      @character_creation.determine_attributes(strength: "B", agility: "B", wits: "B", empathy: "C")

      @character_creation.determine_skills(force: "B")

      assert_raises CharacterCreation::InvalidSkillsError do
        @character_creation.determine_skills(melee: "B")
      end
    end
  end
end
