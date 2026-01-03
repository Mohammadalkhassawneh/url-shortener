require 'rails_helper'

RSpec.describe "Urls", type: :request do
  describe "POST /encode" do
    it "returns a shortened URL for a valid URL" do
      post '/encode', params: { url: 'https://codesubmit.io/library/react' }

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body).to have_key('short_url')
      expect(body).to have_key('short_code')
      expect(body['short_url']).to match(/http:\/\/.+\/.+/)
    end

    it "returns the same short code for duplicate URLs" do
      url = 'https://example.com/test'

      post '/encode', params: { url: url }
      first_body = JSON.parse(response.body)

      post '/encode', params: { url: url }
      second_body = JSON.parse(response.body)

      expect(first_body['short_code']).to eq(second_body['short_code'])
    end

    it "returns 400 for missing URL" do
      post '/encode', params: {}

      expect(response).to have_http_status(:bad_request)
      body = JSON.parse(response.body)
      expect(body).to have_key('error')
    end

    it "returns 422 for invalid URL format" do
      post '/encode', params: { url: 'not-a-valid-url' }

      expect(response).to have_http_status(:unprocessable_entity)
      body = JSON.parse(response.body)
      expect(body['error']).to include('Original url')
    end
  end

  describe "POST /decode" do
    it "returns the original URL for a valid short URL" do
      # First encode
      original_url = 'https://github.com/ruby/ruby'
      post '/encode', params: { url: original_url }
      encode_body = JSON.parse(response.body)
      short_url = encode_body['short_url']

      # Then decode
      post '/decode', params: { short_url: short_url }

      expect(response).to have_http_status(:ok)
      decode_body = JSON.parse(response.body)
      expect(decode_body['original_url']).to eq(original_url)
    end

    it "returns 404 for non-existent short URL" do
      post '/decode', params: { short_url: 'http://localhost/xyz999' }

      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body)
      expect(body).to have_key('error')
    end

    it "returns 400 for missing short_url" do
      post '/decode', params: {}

      expect(response).to have_http_status(:bad_request)
    end
  end

  describe "GET /:short_code" do
    it "redirects to the original URL" do
      # Encode a URL first
      original_url = 'https://www.ruby-lang.org'
      post '/encode', params: { url: original_url }
      body = JSON.parse(response.body)
      short_code = body['short_code']

      get "/#{short_code}"

      expect(response).to have_http_status(:found)
      expect(response).to redirect_to(original_url)
    end

    it "returns 404 for invalid short code" do
      get '/nonexistent'

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "integration test" do
    it "can encode and decode multiple URLs" do
      urls = [
        'https://example.com/page1',
        'https://example.com/page2',
        'https://example.com/page3'
      ]

      short_codes = []

      urls.each do |url|
        post '/encode', params: { url: url }
        body = JSON.parse(response.body)
        short_codes << body['short_code']
      end

      expect(short_codes.uniq.length).to eq(urls.length)

      urls.each_with_index do |url, idx|
        post '/decode', params: { short_url: "http://example.com/#{short_codes[idx]}" }
        body = JSON.parse(response.body)
        expect(body['original_url']).to eq(url)
      end
    end
  end
end
