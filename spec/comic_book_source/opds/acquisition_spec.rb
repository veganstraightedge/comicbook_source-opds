RSpec.describe ComicBookSource::OPDS::Acquisition do
  let(:feed_url) { 'https://comics.example/opds/new' }

  def publication(*links) = OPDS::Publication.new(title: 'Saga 1', links:)

  def link(href, rel: OPDS::Relation::ACQUISITION, type: nil) = OPDS::Link.new(href:, rels: [rel], type:)

  it 'prefers cbz to the other formats' do
    saga = publication link('/saga-1.epub', type: 'application/epub+zip'),
                       link('/saga-1.pdf', type: 'application/pdf'),
                       link('/saga-1.cbr', type: 'application/x-cbr'),
                       link('/saga-1.cbz', type: 'application/vnd.comicbook+zip')

    acquisition = described_class.for(publication: saga, feed_url:)

    expect(acquisition).to eq described_class.new(url: 'https://comics.example/saga-1.cbz', format: 'cbz')
  end

  it 'prefers the first of two links in the same format' do
    saga = publication link('first.cbz', type: 'application/x-cbz'), link('second.cbz', type: 'application/x-cbz')

    expect(described_class.for(publication: saga, feed_url:).url).to eq 'https://comics.example/opds/first.cbz'
  end

  it 'takes open access links in either version’s name' do
    opds1 = publication link('/saga-1.pdf', rel: OPDS::Relation::OPEN_ACCESS, type: 'application/pdf')
    opds2 = publication link('/saga-1.pdf', rel: 'download', type: 'application/pdf')

    expect(described_class.for(publication: opds1, feed_url:).format).to eq 'pdf'
    expect(described_class.for(publication: opds2, feed_url:).format).to eq 'pdf'
  end

  it 'leaves out links to buy, borrow, sample or subscribe' do
    saga = publication link('/buy.cbz', rel: OPDS::Relation::BUY, type: 'application/x-cbz'),
                       link('/borrow.cbz', rel: OPDS::Relation::BORROW, type: 'application/x-cbz'),
                       link('/sample.cbz', rel: OPDS::Relation::SAMPLE, type: 'application/x-cbz'),
                       link('/preview.cbz', rel: 'preview', type: 'application/x-cbz'),
                       link('/subscribe.cbz', rel: OPDS::Relation::SUBSCRIBE, type: 'application/x-cbz')

    expect(described_class.for(publication: saga, feed_url:)).to be_nil
  end

  it 'leaves out links to other formats' do
    saga = publication link('/saga-1.mobi', type: 'application/x-mobipocket-ebook'),
                       link('/saga-1', type: 'text/html')

    expect(described_class.for(publication: saga, feed_url:)).to be_nil
  end

  it 'reads the format of a link without a type from its extension' do
    saga = publication link('/Saga%201.CBZ')

    expect(described_class.for(publication: saga, feed_url:).format).to eq 'cbz'
  end
end
