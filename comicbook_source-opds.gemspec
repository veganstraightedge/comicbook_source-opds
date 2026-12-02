require_relative 'lib/comicbook_source/opds/version'

Gem::Specification.new do |spec|
  spec.name    = 'comicbook_source-opds'
  spec.version = ComicBookSource::OPDS::VERSION
  spec.authors = ['Shane Becker']
  spec.email   = ['veganstraightedge@gmail.com']

  spec.summary     = 'Any OPDS catalog as a source of comic book files, for the comicbook_source gem'
  spec.description = <<~DESCRIPTION
    A source for the comicbook_source gem: browses, searches and downloads comic book files, such as
    .cbz, from any OPDS 1.2 or 2.0 catalog, such as Komga, Kavita, LANraragi or COPS
  DESCRIPTION

  spec.homepage = 'https://github.com/veganstraightedge/comicbook_source-opds'
  spec.license  = 'MIT'

  spec.required_ruby_version = '>= 4.0.10'

  spec.metadata['allowed_push_host'] = 'https://rubygems.org'
  spec.metadata['homepage_uri']      = spec.homepage
  spec.metadata['source_code_uri']   = 'https://github.com/veganstraightedge/comicbook_source-opds'
  spec.metadata['changelog_uri']     = 'https://github.com/veganstraightedge/comicbook_source-opds/blob/main/CHANGELOG.md'

  spec.metadata['rubygems_mfa_required'] = 'true'

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename __FILE__

  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |file|
      ignored_files = %w[
        bin/
        Gemfile
        .gitignore
        .rspec
        script/
        spec/
        .github/
        .rubocop.yml
        .rubocop_todo.yml
        TODO.md
      ]

      (file == gemspec) || file.start_with?(*ignored_files)
    end
  end

  spec.executables   = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']
  spec.bindir        = 'exe'

  # Runtime dependencies
  spec.add_dependency 'addressable', '~> 2.10'
  spec.add_dependency 'comicbook_source', '>= 0.1'
  spec.add_dependency 'opds-feed', '>= 0.1'
end
