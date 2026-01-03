class Url < ApplicationRecord
  BASE62_CHARS = '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ'.freeze

  validates :original_url, presence: true, format: { with: /\Ahttps?:\/\/.+/i }
  validates :short_code, presence: true, uniqueness: true

  before_validation :generate_short_code, on: :create

  def self.encode_url(url)
    existing = find_by(original_url: url)
    return existing if existing

    create!(original_url: url)
  end

  def self.decode_url(short_code)
    find_by(short_code: short_code)
  end

  private

  def generate_short_code
    return if short_code.present?

    loop do
      count = Url.count + 1
      code = encode_base62(count)

      unless Url.exists?(short_code: code)
        self.short_code = code
        break
      end
    end
  end

  def encode_base62(num)
    return '0' if num == 0

    result = ''
    while num > 0
      result = BASE62_CHARS[num % 62] + result
      num /= 62
    end
    result
  end
end
