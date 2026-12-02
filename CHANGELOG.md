# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- The gem's scaffolding: `ComicBookSource::OPDS`, scripts, RSpec and RuboCop
- `ComicBookSource::OPDS`: an OPDS catalog as a source, made from its root feed's `catalog_url:`, a `user_agent:`, and an optional `username:` and `password:`. It's named for the catalog's host unless given a `name:`, its `home_url` is the catalog, and its `credentials` are `:username_and_password`, which a public catalog leaves blank
- `ComicBookSource::OPDS::FORMATS`: the formats a catalog's files are downloaded in, best first: cbz, cbr, cb7, cbt, pdf and epub. Each is known by its media types, such as `application/vnd.comicbook+zip` and `application/x-cbz`, ignoring case and parameters; a plain ZIP, RAR, 7z or TAR archive is taken to be a comic book one
- `ComicBookSource::OPDS#browse`: the catalog's root feed, or the feed a group links to, OPDS 1.2 or 2.0, with its navigation links as groups. A group's ID is its link's absolute URL, resolved against the feed's own. A group whose ID isn't a web URL, or whose feed isn't found, raises `GroupNotFoundError`. Requests follow up to 10 redirects
- Pages: a listing's `next_cursor` is the absolute URL of its feed's next page, and browsing with it as `cursor:` fetches that page. A cursor that isn't a web URL, or whose page isn't found, raises `InvalidCursorError`
- `ComicBookSource::OPDS::HTTPStatusError`: the catalog answered with a failure: its `status` and `url`
