require "unbroken/archetype"

module Unbroken
  class CharacterCreation
    StepOutOfOrderError    = Class.new(StandardError)
    InvalidAttributesError = Class.new(StandardError)
    InvalidSkillsError     = Class.new(StandardError)
    InvalidSpecialtyError  = Class.new(StandardError)
    InvalidGearError       = Class.new(StandardError)

    attr_reader :steps, :current_step
    attr_reader :chosen_archetype
    attr_reader :attributes
    attr_reader :skills
    attr_reader :chosen_specialty
    attr_reader :personality
    attr_reader :gear

    def initialize
      prepare_steps
      @attributes = Hash[[:strength, :agility, :wits, :empathy].zip]
      @skills = {}
      @personality = {}
      @gear = []
      @chosen_archetype = Archetype::NONE

      extend StepDiceVariant if Unbroken.variant.eql?(:step_dice)
    end

    def choose_archetype(archetype)
      raise StepOutOfOrderError unless @current_step.eql?(:archetype)

      if Unbroken.archetypes.include? archetype
        @chosen_archetype = archetype
        move_to_next_step
      else
        raise ArgumentError, "#{archetype.inspect} is not a valid archetype"
      end
    end

    def determine_attributes(strength: nil, agility: nil, wits: nil, empathy: nil)
      raise StepOutOfOrderError unless @current_step.eql?(:attributes)

      @attributes.merge!({ strength:, agility:, wits:, empathy: }.compact)
      check_attributes! and move_to_next_step
    end

    def determine_skills(**skills)
      raise StepOutOfOrderError unless @current_step.eql?(:skills)

      unknown_skills = skills.keys - Unbroken.skills
      unknown_skills.empty? or raise ArgumentError, "#{unknown_skills.first.inspect} is not a valid skill"

      @skills.merge!(skills)
      check_skills! and move_to_next_step
    end

    def choose_specialty(specialty)
      raise StepOutOfOrderError unless @current_step.eql?(:specialty)

      Unbroken.specialties.include?(specialty) or raise ArgumentError, "#{specialty.inspect} is not a valid specialty"

      if @chosen_archetype.specialties.any? && !@chosen_archetype.specialties.include?(specialty)
        raise InvalidSpecialtyError, "the specialty must be one of the archetype's specialties"
      end

      @chosen_specialty = specialty
      move_to_next_step
    end

    def determine_personality(**traits)
      raise StepOutOfOrderError unless @current_step.eql?(:personality)

      @personality = traits
      move_to_next_step
    end

    def pick_gear(*items)
      raise StepOutOfOrderError unless @current_step.eql?(:gear)

      if @chosen_archetype.gear.any? && (items - @chosen_archetype.gear).any?
        raise InvalidGearError, "the gear must be picked from the archetype's list"
      end

      @gear = items
      move_to_next_step
    end

    def health
      case Unbroken.vitality_system
      when :health_and_resolve, :just_health
        1 + (@attributes.values_at(:strength, :agility).sum(0.0) / 2).ceil
      else
        nil
      end
    end

    def resolve
      case Unbroken.vitality_system
      when :health_and_resolve
        1 + (@attributes.values_at(:wits, :empathy).sum(0.0) / 2).ceil
      else
        nil
      end
    end

    private

    def prepare_steps
      steps = [:attributes, :skills, :specialty, :personality, :gear, :name]
      steps.unshift(:archetype) if Unbroken.archetypes.any?

      @steps        = steps.to_enum
      @current_step = @steps.next
    end

    def check_attributes!
      @attributes.compact.each do |name, score|
        @chosen_archetype.valid_attribute_value?(name, score) or raise InvalidAttributesError, "#{score} is not a valid #{name} score"
      end

      return unless @attributes.values.all?

      total    = @attributes.values.sum
      expected = Unbroken.attribute_points

      total.eql?(expected) or raise InvalidAttributesError, "attributes must total #{expected} points, got #{total}"
    end

    def check_skills!
      @skills.each do |name, level|
        @chosen_archetype.valid_skill_level?(name, level) or raise InvalidSkillsError, "#{level} is not a valid #{name} level"
      end

      total    = @skills.values.sum
      expected = Unbroken.skill_points

      total <= expected or raise InvalidSkillsError, "skills cannot total more than #{expected} points, got #{total}"

      total.eql?(expected)
    end

    def move_to_next_step
      @current_step = @steps.next
    end

    module StepDiceVariant
      DIE_SIZES = { "A" => 12, "B" => 10, "C" => 8, "D" => 6 }.freeze
      STARTING_SKILL_QUOTAS = { "B" => 1, "C" => 2, "D" => 3 }.freeze

      def health
        if [:attribute_damage, :conditions].include?(Unbroken.vitality_system)
          nil
        else
          ((DIE_SIZES.fetch(@attributes[:strength]) + DIE_SIZES.fetch(@attributes[:agility])) / 4.0).ceil
        end
      end

      def resolve
        if Unbroken.vitality_system.eql?(:health_and_resolve)
          ((DIE_SIZES.fetch(@attributes[:wits]) + DIE_SIZES.fetch(@attributes[:empathy])) / 4.0).ceil
        else
          nil
        end
      end

      private

      def check_skills!
        @skills.each do |name, level|
          STARTING_SKILL_QUOTAS.key?(level) or raise InvalidSkillsError, "#{level.inspect} is not a valid #{name} level"

          if level.eql?("B") && @chosen_archetype.skills.any? && !@chosen_archetype.skills.include?(name)
            raise InvalidSkillsError, "the B skill must be one of the archetype's skills"
          end
        end

        tally = @skills.values.tally
        STARTING_SKILL_QUOTAS.each do |level, quota|
          tally.fetch(level, 0) <= quota or raise InvalidSkillsError, "no more than #{quota} skills can be #{level}"
        end

        tally.eql?(STARTING_SKILL_QUOTAS)
      end

      def check_attributes!
        return unless @attributes.values.all?

        ranks = { "A" => 3, "B" => 2, "C" => 1, "D" => 0 }
        total = @attributes.values.sum { |letter| ranks[letter] }

        total.eql?(7) or raise InvalidAttributesError
      end
    end
  end
end
