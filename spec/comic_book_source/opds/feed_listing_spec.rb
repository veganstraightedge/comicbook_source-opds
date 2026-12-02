require 'bigdecimal'

RSpec.describe ComicBookSource::OPDS::FeedListing do
  it 'writes a whole series position without a fraction' do
    expect(described_class.number(3)).to eq '3'
    expect(described_class.number(3.0)).to eq '3'
    expect(described_class.number(BigDecimal('0'))).to eq '0'
  end

  it 'writes a fractional series position as it is' do
    expect(described_class.number(0.5)).to eq '0.5'
    expect(described_class.number(BigDecimal('1.25'))).to eq '1.25'
  end

  it 'reads the year a publication date starts with' do
    expect(described_class.year('1913-01-01')).to eq 1913
    expect(described_class.year('1917')).to eq 1917
    expect(described_class.year('2022-09-13T14:46:55Z')).to eq 2022
  end

  it 'reads no year from a date that doesn’t start with one' do
    expect(described_class.year('C95')).to be_nil
    expect(described_class.year('95-01-01')).to be_nil
    expect(described_class.year('')).to be_nil
  end
end
