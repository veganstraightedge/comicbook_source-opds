# comicbook_source-opds

Any [OPDS](https://opds.io) catalog as a source of comic book files, such as .cbz: Komga, Kavita, LANraragi, COPS, a friend's Longbox, or a public-domain archive. Add its URL, then browse, search and download from it.

It's a source for [comicbook_source](https://github.com/veganstraightedge/comicbook_source), reading feeds with [opds-feed](https://github.com/veganstraightedge/opds-feed), and the Ruby counterpart of [ComicBookSourceOPDS.swift](https://github.com/veganstraightedge/ComicBookSourceOPDS.swift).

## Installation

```ruby
gem 'comicbook_source-opds'
```

Until comicbook_source and opds-feed are released, take them from GitHub:

```ruby
gem 'comicbook_source', github: 'veganstraightedge/comicbook_source', branch: 'source-protocol-and-folder-source'
gem 'opds-feed', github: 'veganstraightedge/opds-feed', branch: 'read-and-write-opds-feeds'
```

## Usage

```ruby
require 'comicbook_source/opds'

source = ComicBookSource::OPDS.new catalog_url: 'https://comics.example/opds',
                                   user_agent:  'MyApp/1.0',
                                   username:    'reader', # leave out for a public catalog
                                   password:    'secret'

top    = source.browse                          # the root feed
nexts  = source.browse cursor: top.next_cursor  # its next page
series = source.browse top.groups.first         # a navigation link
found  = source.search 'saga'
path   = source.download found.items.first, to: inbox do |progress|
  puts progress.fraction_completed
end
```

- **Groups** are a feed's navigation links, with their absolute URLs as their IDs. An OPDS 2.0 group with a page of its own is a group too, and its navigation links are groups.
- **Items** are a feed's publications (and its OPDS 2.0 groups' publications), each listed once, that have a link to download in a comic book format. An item's ID is that link's absolute URL. It has the publication's title, series and number (from `belongsTo.series` or `schema:Series`), year, publisher, cover and format.
- **Formats** (`ComicBookSource::OPDS::FORMATS`): of a publication's generic and open access acquisition links, the best is taken, in this order: cbz, cbr, cb7, cbt, pdf, epub. Each is known by its media types, such as `application/vnd.comicbook+zip` or `application/x-cbz`, or by its extension when a link has no type. Links to buy, borrow, sample or subscribe are left out.
- **Pages**: a listing's `next_cursor` is the URL of its feed's next page.
- **Search** uses the root feed's search link: an OPDS 2.0 template, or an OPDS 1.2 OpenSearch description. A catalog without one finds nothing.
- **Downloads** are named for the URL's last part when it ends in a comic book extension, or else for the item's title and format. They're written a chunk at a time with progress, and never replace a file.
- **Signing in**: the username and password are sent with HTTP Basic authentication, only to the catalog's own server (its scheme, host and port), even across redirects. `credentials` is `:username_and_password`, for an app to draw its form from. A refusal raises `ComicBookSource::UnauthorizedError`, and another failure `ComicBookSource::OPDS::HTTPStatusError`.

Inside `ComicBookSource::OPDS`, opds-feed's module is `::OPDS`, since `OPDS` there is this class.

## Development

```sh
script/bootstrap # install dependencies
script/test      # RSpec, then RuboCop
script/console   # an IRB session with the gem loaded
```

The specs read real feeds saved in `spec/fixtures/`, answered through WebMock by `spec/support/fixture_catalog.rb`, so they never touch the network. The feeds are the ones [opds-feed](https://github.com/veganstraightedge/opds-feed) specs with, saved on 2026-12-02 from:

- the [COPS](https://github.com/seblucas/cops) demo, served here as cops.example
- the [LANraragi](https://github.com/Difegue/LANraragi) demo, served here as lanraragi.example
- the OPDS 2.0 test catalog, test.opds.io
- the Feedbooks / Cantook catalog, catalog.feedbooks.com

`files/simple.cbz` and `files/single_page.pdf` are [comicbook](https://github.com/veganstraightedge/comicbook)'s fixtures.

## License

[MIT](LICENSE.md)
