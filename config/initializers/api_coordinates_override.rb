# frozen_string_literal: true

# graphql 2.6 は NaN・Infinity の Float を返すとクエリ全体を 500 にするので、
# 座標が有限でないときは coordinates を null にする
Rails.application.config.to_prepare do
  module DecidimCfjFiniteCoordinates
    def coordinates
      return if [object.latitude, object.longitude].any? { |value| value.is_a?(Float) && !value.finite? }

      super
    end
  end

  Decidim::Core::LocalizableInterface.prepend(DecidimCfjFiniteCoordinates) unless Decidim::Core::LocalizableInterface.include?(DecidimCfjFiniteCoordinates)
end
