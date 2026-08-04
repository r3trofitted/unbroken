module Unbroken
  class Configuration
    VARIANTS         = %i[dice_pool step_dice].freeze
    VITALITY_SYSTEMS = %i[health_and_resolve just_health attribute_damage conditions].freeze
    SKILLS           = %i[force melee stamina marksmanship mobility stealth
                          crafting observation survival healing insight persuasion].freeze
    SPECIALTIES      = %i[bodyguard compassion fast_reflexes field_surgeon flyweight gut_feeling
                          hardened hard_hitter healer inquisitive killer lucky menacing merciless
                          musician pack_mule quick_draw reckless second_wind sniper tough true_grit
                          weapon_specialist].freeze

    attr_reader :variant
    attr_reader :vitality_system

    attr_accessor :archetypes
    attr_accessor :attribute_points
    attr_accessor :minimum_attribute_value
    attr_accessor :skills
    attr_accessor :skill_points
    attr_accessor :specialties

    def initialize(variant: :dice_pool, archetypes: [], attribute_points: 14, minimum_attribute_value: 2, vitality_system: :health_and_resolve, skills: SKILLS, skill_points: 10, specialties: SPECIALTIES)
      self.variant = variant
      self.vitality_system = vitality_system

      @archetypes              = archetypes
      @attribute_points        = attribute_points
      @minimum_attribute_value = minimum_attribute_value
      @skills                  = skills
      @skill_points            = skill_points
      @specialties             = specialties
    end

    def variant=(variant)
      if VARIANTS.include?(variant)
        @variant = variant
      else
        raise ArgumentError, "#{variant.inspect} is not one of #{VARIANTS}"
      end
    end

    def vitality_system=(vitality_system)
      if VITALITY_SYSTEMS.include?(vitality_system)
        @vitality_system = vitality_system
      else
        raise ArgumentError, "#{vitality_system.inspect} is not one of #{VITALITY_SYSTEMS}"
      end
    end
  end
end
