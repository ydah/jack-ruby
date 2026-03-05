# frozen_string_literal: true

require_relative "lib/jack/version"

Gem::Specification.new do |spec|
  spec.name = "jack-ruby"
  spec.version = Jack::VERSION
  spec.authors = ["Yudai Takada"]
  spec.email = ["t.yudai92@gmail.com"]

  spec.summary = "Complete Ruby FFI bindings for the JACK Audio Connection Kit"
  spec.description = "Full-featured Ruby bindings for JACK Audio, " \
                     "providing access to audio/MIDI I/O, transport control, " \
                     "session management, and more via FFI. " \
                     "Supports both JACK1 and JACK2."
  spec.homepage = "https://github.com/ydah/jack"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/ydah/jack"
  spec.metadata["changelog_uri"] = "https://github.com/ydah/jack/blob/main/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "https://github.com/ydah/jack/issues"
  spec.metadata["rubygems_mfa_required"] = "true"

  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore .rspec spec/ .github/ .idea/])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "ffi", "~> 1.15"
end
