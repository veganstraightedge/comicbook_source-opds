RSpec.describe ComicBookSource::OPDS, '#download' do
  def source catalog_url, chunk_size: 1_048_576, password: nil, username: nil
    described_class.new catalog_url:, user_agent: FixtureCatalog::USER_AGENT, chunk_size:, password:, username:
  end

  def item(id, title: 'Fate GO MEMO 3', format: 'cbz') = ComicBookSource::Item.new(id:, title:, format:)

  let(:folder)      { Dir.mktmpdir 'comicbook_source-opds' }
  let(:simple_cbz)  { File.binread fixture_path('files/simple.cbz') }
  let(:archive_url) { 'https://lanraragi.example/api/archives/fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a/download' }
  let(:lanraragi)   { source 'https://lanraragi.example/api/opds' }

  after { FileUtils.rm_rf folder }

  it 'downloads an item named for its title and format' do
    path = lanraragi.download item(archive_url), to: folder

    expect(path).to eq File.join(folder, 'Fate GO MEMO 3.cbz')
    expect(File.binread(path)).to eq simple_cbz
  end

  it 'names a file for its URL when it ends in a comic book format' do
    cops   = source 'https://cops.example/feed.php'
    recent = ComicBookSource::Group.new id: 'https://cops.example/feed.php?page=10', title: 'Recent'
    alice  = cops.browse(recent).items.first

    path = cops.download alice, to: folder

    expect(File.basename(path)).to eq 'Alice\'s Adventures in Wonderland - Lewis Carroll.pdf'
  end

  it 'reads the format from the response for an item without one' do
    path = lanraragi.download item(archive_url, format: nil), to: folder

    expect(File.basename(path)).to eq 'Fate GO MEMO 3.cbz'
  end

  it 'keeps a title’s slashes and colons out of its file name' do
    path = lanraragi.download item(archive_url, title: ' .Fate/GO: MEMO 3 '), to: folder

    expect(File.basename(path)).to eq 'Fate-GO- MEMO 3.cbz'
  end

  it 'makes the folder when it isn’t there' do
    inbox = File.join folder, 'Inbox'

    path = lanraragi.download item(archive_url), to: inbox

    expect(path).to eq File.join(inbox, 'Fate GO MEMO 3.cbz')
  end

  it 'reports progress a chunk at a time' do
    reports = []

    source('https://lanraragi.example/api/opds', chunk_size: 4_096).download(item(archive_url), to: folder) { reports << it }

    expect(reports).to eq [
      ComicBookSource::DownloadProgress.new(bytes_written: 0, total_bytes: 10_638),
      ComicBookSource::DownloadProgress.new(bytes_written: 4_096, total_bytes: 10_638),
      ComicBookSource::DownloadProgress.new(bytes_written: 8_192, total_bytes: 10_638),
      ComicBookSource::DownloadProgress.new(bytes_written: 10_638, total_bytes: 10_638)
    ]
  end

  it 'never replaces a file' do
    existing = File.join folder, 'Fate GO MEMO 3.cbz'
    File.write existing, 'mine'

    expect { lanraragi.download item(archive_url), to: folder }
      .to raise_error(ComicBookSource::DestinationExistsError) { expect(it.path).to eq existing }
    expect(File.read(existing)).to eq 'mine'
  end

  it 'removes the partial file when its block raises' do
    expect { lanraragi.download(item(archive_url), to: folder) { raise Interrupt if it.bytes_written.positive? } }
      .to raise_error Interrupt
    expect(Dir.children(folder)).to be_empty
  end

  it 'refuses an item whose ID isn’t a web URL' do
    expect { lanraragi.download item('Image/Saga/Saga 1.cbz'), to: folder }
      .to raise_error(ComicBookSource::ItemNotFoundError) { expect(it.id).to eq 'Image/Saga/Saga 1.cbz' }
  end

  it 'refuses an item whose file isn’t found' do
    id = 'https://lanraragi.example/api/archives/missing/download'

    expect { lanraragi.download item(id, title: 'Missing'), to: folder }
      .to raise_error(ComicBookSource::ItemNotFoundError) { expect(it.id).to eq id }
    expect(Dir.children(folder)).to be_empty
  end

  it 'signs in to download' do
    id        = 'https://private.example/api/archives/fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a/download'
    signed_in = source 'https://private.example/api/opds',
                       username: FixtureCatalog::USERNAME,
                       password: FixtureCatalog::PASSWORD

    path = signed_in.download item(id), to: folder

    expect(File.binread(path)).to eq simple_cbz
  end

  it 'is refused a download without signing in' do
    id = 'https://private.example/api/archives/fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a/download'

    expect { source('https://private.example/api/opds').download item(id), to: folder }
      .to raise_error ComicBookSource::UnauthorizedError
  end
end
