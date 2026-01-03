require 'rails_helper'

RSpec.describe Url, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:original_url) }
    
    it 'validates URL format' do
      url = Url.new(original_url: 'not-a-url')
      expect(url.valid?).to be false
      expect(url.errors[:original_url]).to be_present
    end

    it 'accepts valid HTTP URL' do
      url = Url.new(original_url: 'http://example.com')
      url.valid?
      expect(url.errors[:original_url]).to be_empty
    end

    it 'accepts valid HTTPS URL' do
      url = Url.new(original_url: 'https://example.com')
      url.valid?
      expect(url.errors[:original_url]).to be_empty
    end
  end

  describe '.encode_url' do
    it 'creates a new shortened URL' do
      expect {
        Url.encode_url('https://example.com')
      }.to change(Url, :count).by(1)
    end

    it 'returns existing URL if already encoded' do
      url = 'https://example.com/test'
      first = Url.encode_url(url)

      expect {
        second = Url.encode_url(url)
        expect(second.id).to eq(first.id)
      }.not_to change(Url, :count)
    end

    it 'generates a short code' do
      url = Url.encode_url('https://github.com')
      expect(url.short_code).to be_present
      expect(url.short_code.length).to be > 0
    end
  end

  describe '.decode_url' do
    it 'finds URL by short code' do
      url = Url.encode_url('https://example.com')
      found = Url.decode_url(url.short_code)

      expect(found).to eq(url)
      expect(found.original_url).to eq('https://example.com')
    end

    it 'returns nil for non-existent short code' do
      result = Url.decode_url('nonexistent')
      expect(result).to be_nil
    end
  end

  describe 'short code generation' do
    it 'generates unique short codes' do
      urls = 5.times.map { |i| Url.encode_url("https://example.com/#{i}") }
      short_codes = urls.map(&:short_code)

      expect(short_codes.uniq.length).to eq(short_codes.length)
    end

    it 'uses base62 encoding' do
      url = Url.encode_url('https://example.com')
      expect(url.short_code).to match(/^[0-9a-zA-Z]+$/)
    end
  end
end
