class UrlsController < ApplicationController
  def encode
    url = params[:url]

    if url.blank?
      render json: { error: 'URL is required' }, status: :bad_request
      return
    end

    shortened_url = Url.encode_url(url)

    if shortened_url.persisted?
      short_url = build_short_url(shortened_url.short_code)
      render json: {
        short_url: short_url,
        short_code: shortened_url.short_code
      }, status: :ok
    else
      render json: { error: shortened_url.errors.full_messages.join(', ') },
             status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.record.errors.full_messages.join(', ') },
           status: :unprocessable_entity
  rescue => e
    render json: { error: 'Something went wrong' }, status: :internal_server_error
  end
  def decode
    short_url = params[:short_url]

    if short_url.blank?
      render json: { error: 'short_url is required' }, status: :bad_request
      return
    end

    short_code = short_url.split('/').last

    url = Url.decode_url(short_code)

    if url
      render json: { original_url: url.original_url }, status: :ok
    else
      render json: { error: 'Short URL not found' }, status: :not_found
    end
  rescue => e
    render json: { error: 'Something went wrong' }, status: :internal_server_error
  end

  def redirect
    short_code = params[:short_code]
    url = Url.decode_url(short_code)

    if url
      redirect_to url.original_url, allow_other_host: true
    else
      render plain: 'URL not found', status: :not_found
    end
  end

  private

  def build_short_url(short_code)
    "#{request.base_url}/#{short_code}"
  end
end
