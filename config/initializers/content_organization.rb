# frozen_string_literal: true

# Renders content for the organization it belongs to where the request does
# not tell the organization, such as in a job or a mailer. The organization is
# passed where decidim/decidim#18228 passes it.
module DecidimCfjContentOrganization
  def self.with(organization)
    previous = DecidimCfjBlobRendererScope::Current.organization
    DecidimCfjBlobRendererScope::Current.organization = organization if previous.nil?
    yield
  ensure
    DecidimCfjBlobRendererScope::Current.organization = previous
  end

  module Model
    def formatted_body(*)
      DecidimCfjContentOrganization.with(try(:organization) || try(:proposal).try(:organization)) { super }
    end
  end

  module Event
    def resource_title
      DecidimCfjContentOrganization.with(resource.try(:organization)) { super }
    end
  end

  module SearchFields
    def mapped(resource)
      DecidimCfjContentOrganization.with(retrieve_organization(resource)) { super }
    end
  end

  module Presenter
    def title(*)
      DecidimCfjContentOrganization.with(try(:organization)) { super }
    end

    def editor_locales(*)
      DecidimCfjContentOrganization.with(try(:organization)) { super }
    end

    def plain_locales(*)
      DecidimCfjContentOrganization.with(try(:organization)) { super }
    end
  end

  module Helper
    def decidim_rich_text(html, **)
      DecidimCfjContentOrganization.with(try(:organization) || try(:current_organization)) { super }
    end

    private

    def content_handle_locale(body, *)
      DecidimCfjContentOrganization.with(try(:organization) || try(:current_organization)) { super }
    end
  end
end

Rails.application.config.to_prepare do
  Decidim::Comments::Comment.prepend(DecidimCfjContentOrganization::Model)
  Decidim::Proposals::ProposalNote.prepend(DecidimCfjContentOrganization::Model)
  Decidim::Events::BaseEvent.prepend(DecidimCfjContentOrganization::Event)
  Decidim::SearchResourceFieldsMapper.prepend(DecidimCfjContentOrganization::SearchFields)
  Decidim::ResourcePresenter.prepend(DecidimCfjContentOrganization::Presenter)
  Decidim::SanitizeHelper.prepend(DecidimCfjContentOrganization::Helper)
end
