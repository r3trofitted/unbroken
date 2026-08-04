require_relative "lib/unbroken/version"

Gem::Specification.new do |spec|
  spec.name    = "unbroken"
  spec.version = Unbroken::VERSION
  spec.authors = ["Ronan Limon Duparcmeur"]
  spec.email   = ["ronan@2-45.pm"]

  spec.summary                     = "A library to create and manage characters for the Year Zero Engine by Fria Ligan AB."
  spec.homepage                    = "https://github.com/r3trofitted/unbroken"
  spec.license                     = "MIT"
  spec.required_ruby_version       = ">= 4.0.0"

  spec.files         = Dir["lib/**/*", "LICENSE.txt", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_development_dependency "rake"
  spec.add_development_dependency "minitest"
  spec.add_development_dependency "minitest-reporters"

  spec.metadata["homepage_uri"]          = spec.homepage
  spec.metadata["source_code_uri"]       = "https://github.com/r3trofitted/unbroken"
  spec.metadata["rubygems_mfa_required"] = "true"
end
