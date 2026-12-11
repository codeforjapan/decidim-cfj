# frozen_string_literal: true

# The redirect to the path with the locale builds the destination from the
# decoded path, and Rails fails to parse it (500) when the path has characters
# such as "{", a space or a double quote. Escape each segment of the path.
module DecidimCfjLocaleRedirectsEscape
  private

  def append_locale(path, locale)
    super(path.to_s.split("/", -1).map { |segment| ERB::Util.url_encode(segment) }.join("/"), locale)
  end
end

Decidim::Routes::LocaleRedirects.prepend(DecidimCfjLocaleRedirectsEscape)
