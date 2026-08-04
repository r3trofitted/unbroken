# Unbroken

A Ruby library to create player characters for tabletop games built on Free League's
[Year Zero Engine](https://freeleaguepublishing.com/games/year-zero-engine/)
(Mutant: Year Zero, Forbidden Lands, Alien, and others).

It walks a character through the [SRD]()'s creation steps, with configuration options
to accommodate the SDR's variations (e.g. dice pool vs step dice).

## Installation

```bash
gem install unbroken
```

## Requirements

* Ruby

## Usage

```ruby
require "unbroken"
require "unbroken/archetype"
require "unbroken/character_creation"

stalker = Unbroken::Archetype.new(name: :stalker, skills: [:mobility, :marksmanship], key_attribute: :agility)

Unbroken.configure do |config|
  config.variant    = :dice_pool # or :step_dice
  config.archetypes = [stalker]
end

character = Unbroken::CharacterCreation.new
character.choose_archetype(stalker)
character.determine_attributes(strength: 4, agility: 3, wits: 3, empathy: 4)

character.health   #=> 5
character.resolve  #=> 5
```

See `Unbroken::Configuration` for the full set of options.

## Development

After checking out the repo, run `bin/setup` to install dependencies, then `rake test` to run the test suite. `bin/console` gives you an interactive prompt to experiment.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/r3trofitted/unbroken.

## Resources

You can find the YZE SRD [here](https://freeleaguepublishing.com/wp-content/uploads/2023/11/YZE-Standard-Reference-Document.pdf).

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
