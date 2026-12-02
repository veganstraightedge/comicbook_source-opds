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
- Publications as items: a feed's publications, and its OPDS 2.0 groups' publications, each listed once, are its items. An item's ID is the absolute URL of its best link to download it from: a generic or open access acquisition link in the best of `FORMATS`, or the first of those. Links to buy, borrow, sample or subscribe are left out, and so is a publication without a link in a comic book format. An item has the publication's title, its first series' name and position as its series and number, the year its publication date starts with, its publisher, its cover (or else its thumbnail), and the link's format
- OPDS 2.0 groups: a group with a page of its own (a "self" link) is listed as a group, titled with the group's title, and a group's navigation links are groups too
- `ComicBookSource::OPDS#search`: the catalog's results for a query, found with its root feed's search link: an OPDS 2.0 template, filled in with the query, or an OPDS 1.2 OpenSearch description, whose Atom URL template is filled in (or the link's own href, when it's such a template). Results are listed as browsing lists a feed, a page at a time. A blank query, or a catalog without a search link, finds nothing
- `ComicBookSource::OPDS#download`: downloads an item's file from its ID's URL into a folder, making the folder when it isn't there, a chunk at a time (`chunk_size:`, 1 MiB unless given), yielding a `DownloadProgress` before the first chunk and after each one, with the response's `Content-Length` as the total. The file is named for the last part of its URL when that ends in a comic book format's extension, or else for the item's title and format, the format read from the response's media type when the item has none; slashes and colons become hyphens. It never replaces a file: the file is opened exclusively, and raises `DestinationExistsError` when there's one there. When the block raises, or writing fails, the partial file is removed. An item whose ID isn't a web URL, or whose file isn't found, raises `ItemNotFoundError`
- Signing in: with a `username:` and `password:`, each request to the catalog's own server (its scheme, host and port) signs in with HTTP Basic authentication. They're never sent to another server, even when a request is redirected to one. A 401 or 403 raises `UnauthorizedError`
- `ComicBookSource::OPDS::HTTPStatusError`: the catalog answered with a failure: its `status` and `url`
