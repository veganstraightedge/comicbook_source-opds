# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- The gem's scaffolding: `ComicBookSource::OPDS`, scripts, RSpec and RuboCop
- `ComicBookSource::OPDS`: an OPDS catalog as a source, made from its root feed's `catalog_url:`, a `user_agent:`, and an optional `username:` and `password:`. It's named for the catalog's host unless given a `name:`, its `home_url` is the catalog, and its `credentials` are `:username_and_password`, which a public catalog leaves blank
- `ComicBookSource::OPDS::FORMATS`: the formats a catalog's files are downloaded in, best first: cbz, cbr, cb7, cbt, pdf and epub. Each is known by its media types, such as `application/vnd.comicbook+zip` and `application/x-cbz`, ignoring case and parameters; a plain ZIP, RAR, 7z or TAR archive is taken to be a comic book one
