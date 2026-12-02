RSpec.describe ComicBookSource::OPDS::Client do
  def source username: nil, password: nil
    ComicBookSource::OPDS.new catalog_url: 'https://private.example/api/opds',
                              user_agent:  FixtureCatalog::USER_AGENT,
                              password:,
                              username:
  end

  let(:signed_in) { source username: FixtureCatalog::USERNAME, password: FixtureCatalog::PASSWORD }

  it 'signs in with HTTP Basic authentication' do
    expect(signed_in.browse.items.size).to eq 5
  end

  it 'is refused without a username and password' do
    expect { source.browse }
      .to raise_error ComicBookSource::UnauthorizedError,
                      'The source refused the credentials: The catalog answered with HTTP status 401.'
  end

  it 'is refused with the wrong password' do
    expect { source(username: FixtureCatalog::USERNAME, password: 'wrong').browse }
      .to raise_error(ComicBookSource::UnauthorizedError) { expect(it.reason).to eq 'The catalog answered with HTTP status 401.' }
  end

  it 'sends no credentials to another server' do
    listing = signed_in.browse cursor: 'https://elsewhere.example/api/opds'

    expect(listing.items.size).to eq 5
  end

  it 'sends no credentials when redirected to another server' do
    elsewhere = ComicBookSource::Group.new id: 'https://private.example/elsewhere', title: 'Elsewhere'

    expect(signed_in.browse(elsewhere).items.size).to eq 5
  end
end
