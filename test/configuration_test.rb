require "test_helper"

module Unbroken
  class ConfigurationTest < TestCase
    def test_default_variant_is_dice_pool
      assert_equal :dice_pool, Unbroken.config.variant
    end

    def test_cofigure_the_variant
      Unbroken.configure { it.variant = :dice_pool }
      assert_equal :dice_pool, Unbroken.config.variant

      Unbroken.configure { it.variant = :step_dice }
      assert_equal :step_dice, Unbroken.config.variant

      error = assert_raises(ArgumentError) do
        Unbroken.configure { it.variant = :invalid_variant }
      end
      assert_equal ":invalid_variant is not one of [:dice_pool, :step_dice]", error.message
    end

    def test_reset_config!
      Unbroken.configure { it.variant = :step_dice }

      Unbroken.reset_config!

      assert_equal :dice_pool, Unbroken.config.variant
    end

    def test_attribute_points
      # Default value
      assert_equal 14, Unbroken.config.attribute_points

      # Setting a different value
      Unbroken.configure { it.attribute_points = 16 }
      assert_equal 16, Unbroken.config.attribute_points
    end

    def test_skills
      # Default value: the 12 core skills from the SRD
      assert_equal 12, Unbroken.config.skills.size
      assert_includes Unbroken.config.skills, :stealth

      # Setting a different value
      Unbroken.configure { it.skills = [:hacking, :piloting] }
      assert_equal [:hacking, :piloting], Unbroken.config.skills
    end

    def test_skill_points
      # Default value
      assert_equal 10, Unbroken.config.skill_points

      # Setting a different value
      Unbroken.configure { it.skill_points = 12 }
      assert_equal 12, Unbroken.config.skill_points
    end

    def test_specialties
      # Default value: the example specialties from the SRD
      assert_includes Unbroken.config.specialties, :sniper

      # Setting a different value
      Unbroken.configure { it.specialties = [:hotshot_pilot] }
      assert_equal [:hotshot_pilot], Unbroken.config.specialties
    end

    def test_minimum_attribute_value
      # Default value
      assert_equal 2, Unbroken.config.minimum_attribute_value

      # Setting a different value
      Unbroken.configure { it.minimum_attribute_value = 1 }
      assert_equal 1, Unbroken.config.minimum_attribute_value
    end

    def test_default_vitality_system_is_health_and_resolve
      assert_equal :health_and_resolve, Unbroken.config.vitality_system
    end

    def test_configure_the_vitality_system
      Unbroken.configure { it.vitality_system = :just_health }
      assert_equal :just_health, Unbroken.config.vitality_system

      error = assert_raises(ArgumentError) do
        Unbroken.configure { it.vitality_system = :invalid_vitality_system }
      end
      assert_equal ":invalid_vitality_system is not one of [:health_and_resolve, :just_health, :attribute_damage, :conditions]", error.message
    end
  end
end
