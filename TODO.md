# TODO

## TODO

- Depend on released comicbook_source and opds-feed, rather than their GitHub branches, once they're released.
- Fill in an item's file size from an OPDS 1.2 link's `length` attribute, once opds-feed reads it.
- Use OPDS Page Streaming links to read a comic without downloading it, once comicbook_source has a way to.
- Facets, such as LANraragi's categories, as groups, if they're wanted.
- OPDS Authentication 1.0 documents, for catalogs that sign in some other way than HTTP Basic.
- Cache the root feed and OpenSearch description between searches, if fetching them each time is slow.

## Decisions to review

- Names: the source is the class `ComicBookSource::OPDS`, as comicinfo-metron's is the class `ComicInfo::Metron`, required as `comicbook_source/opds`. Inside it, opds-feed's module has to be written `::OPDS`. Its other error is `ComicBookSource::OPDS::HTTPStatusError` (`status`, `url`), a `ComicBookSource::Error`.
- `credentials` is always `:username_and_password`, so an app always offers the fields; a public catalog leaves them blank.
- `user_agent:` is required, as comicinfo-metron's is. `name` defaults to the catalog URL's host, since the feed's own title would need a request.
- IDs: a group's ID is its feed's absolute URL, and an item's is the absolute URL of the link it downloads from, so either can be kept and rebuilt from its ID alone. A cursor is the absolute URL of the next page. Any http or https URL is accepted as a group ID or cursor, not only the catalog's own, but credentials go only to the catalog's server.
- HTTP: Ruby's net/http, following up to 10 redirects itself; a request is signed in (Basic, sent up front) only when it's to the catalog's scheme, host and port, so a redirect elsewhere drops the credentials. 401 and 403 both raise `UnauthorizedError` with "The catalog answered with HTTP status 401.".
- 404 maps to `GroupNotFoundError` for a group, `InvalidCursorError` for a cursor, and `ItemNotFoundError` for a download; for the root feed it's `HTTPStatusError`.
- Formats: best first cbz, cbr, cb7, cbt, pdf, epub (cbt added between cb7 and pdf; cba left out). `application/zip`, `application/x-rar-compressed`/`application/vnd.rar`, `application/x-7z-compressed` and `application/x-tar` are taken as cbz, cbr, cb7 and cbt. A link without a type is known by its extension. Other types, and indirect acquisitions, are left out.
- Only generic and open access acquisition links are downloaded from; a publication with none in a comic book format isn't listed, so a store's search may list nothing.
- Listing a feed: groups are its navigation links, then for each OPDS 2.0 group a group for its "self" link and its navigation links. Items are the feed's publications, then each group's, deduplicated by ID; groups aren't deduplicated. Facets aren't listed.
- Item details: series and number from the first series (a whole position as "3", else "0.5", through `Float`); year from a publication date's first four digits; cover is the cover link, else the thumbnail. File size is left `nil`.
- Search: a templated link is expanded with `query`; an href with `{searchTerms}` is used as an OpenSearch template directly; any other search link is fetched as an OpenSearch description, whose Atom URL (else its first URL) is filled in. The root feed (and description) are fetched on every first-page search. A query is stripped; a blank one finds nothing.
- Download names: the URL's last path segment, percent-decoded, when its extension is a comic book format, else the title plus the item's format, or the response's media type's. `Content-Disposition` is ignored (no header parser). Slashes and colons become hyphens, and leading dots are dropped.
- Downloads are opened with `'wbx'`, so an existing file is never replaced, even one that appears during the request. The total is the response's `Content-Length`.
- Specs: WebMock answers every request with `FixtureCatalog#answer`, a catch-all stub serving the same saved feeds and files as the Swift package's `URLProtocol`, with the same routes and User-Agent check, rather than an in-process server.
- Dependencies: `addressable` (already opds-feed's) is a direct dependency, for resolving relative hrefs. comicbook_source and opds-feed are named in the gemspec (`>= 0.1`) and taken from their GitHub branches in the Gemfile.
