RSpec.describe ComicBookSource::OPDS::DownloadFormat do
  {
    'application/epub+zip'          => 'epub',
    'application/pdf'               => 'pdf',
    'application/vnd.comicbook+zip' => 'cbz',
    'application/vnd.comicbook-rar' => 'cbr',
    'application/vnd.rar'           => 'cbr',
    'application/x-7z-compressed'   => 'cb7',
    'application/x-cb7'             => 'cb7',
    'application/x-cbr'             => 'cbr',
    'application/x-cbt'             => 'cbt',
    'application/x-cbz'             => 'cbz',
    'application/x-rar-compressed'  => 'cbr',
    'application/x-tar'             => 'cbt',
    'application/zip'               => 'cbz'
  }.each do |media_type, format|
    it "knows #{media_type} is #{format}" do
      expect(described_class.for_media_type(media_type)).to eq format
    end
  end

  it 'ignores a media type’s case and parameters' do
    expect(described_class.for_media_type('Application/X-CBZ; charset=binary')).to eq 'cbz'
  end

  it 'doesn’t know other media types' do
    expect(described_class.for_media_type('application/x-mobipocket-ebook')).to be_nil
    expect(described_class.for_media_type('text/html')).to be_nil
    expect(described_class.for_media_type(nil)).to be_nil
  end

  it 'knows a comic book format’s extension' do
    expect(described_class.for_extension('CBZ')).to eq 'cbz'
    expect(described_class.for_extension('.pdf')).to eq 'pdf'
    expect(described_class.for_extension('mobi')).to be_nil
    expect(described_class.for_extension('')).to be_nil
  end

  it 'prefers cbz, then cbr, cb7, cbt, pdf and epub' do
    expect(ComicBookSource::OPDS::FORMATS).to eq %w[cbz cbr cb7 cbt pdf epub]
  end
end
