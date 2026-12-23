# frozen_string_literal: true

# Checks the organization of a proposal, a meeting or a user referenced in
# content when the reference is rendered, as decidim/decidim#18228 does.
module DecidimCfjContentReferencesScope
  # The record of a GlobalID, when the reference is rendered.
  def self.resource(gid)
    record = GlobalID::Locator.locate(gid)
    record if in_organization?(record)
  end

  # Whether the record belongs to the organization content is rendered for.
  # Nothing is rendered when the organization is not known.
  def self.in_organization?(record)
    organization = DecidimCfjBlobRendererScope::Current.organization
    return false if record.nil? || organization.nil?

    owner = record.try(:organization)
    owner.nil? || owner == organization
  end

  module MentionResource
    protected

    def replace_pattern(text, pattern, editor:)
      replace_pattern_by_context(text, pattern) do |resource_gid, context|
        resource = DecidimCfjContentReferencesScope.resource(resource_gid)
        next "" unless resource
        next render_resource_url(resource, editor:) if context.attribute?

        editor ? render_editor(resource_gid, resource) : render_resource_link(resource)
      end
    end

    def replace_plain_text(text)
      text.gsub(self.class::GLOBAL_ID_REGEX) do |resource_gid|
        resource = DecidimCfjContentReferencesScope.resource(resource_gid)
        resource ? presenter_for(resource).title : ""
      rescue ActiveRecord::RecordNotFound
        ""
      end
    end
  end

  module UserMention
    protected

    def replace_pattern(text, pattern, editor:)
      replace_pattern_by_context(text, pattern) do |user_gid, context|
        user = DecidimCfjContentReferencesScope.resource(user_gid)
        next "" unless user
        next render_profile_path(user) if context.attribute?

        editor ? render_editor(user) : render_text(user)
      end
    end

    def replace_plain_text(text)
      text.gsub(self.class::GLOBAL_ID_REGEX) do |user_gid|
        user = DecidimCfjContentReferencesScope.resource(user_gid)
        user ? presenter_for(user).nickname : ""
      rescue ActiveRecord::RecordNotFound
        ""
      end
    end
  end

  module ResourceReference
    def render(_options = nil)
      replace_pattern_by_context(content, regex, on_missing: proc { |match, _| "~#{match.split("/").last}" }) do |resource_gid, context|
        resource = DecidimCfjContentReferencesScope.resource(resource_gid)
        next "" unless resource

        context.attribute? ? resource_attribute_value(resource) : resource.presenter.display_mention
      end
    end
  end
end

Rails.application.config.to_prepare do
  Decidim::ContentRenderers::MentionResourceRenderer.prepend(DecidimCfjContentReferencesScope::MentionResource)
  Decidim::ContentRenderers::UserRenderer.prepend(DecidimCfjContentReferencesScope::UserMention)
  Decidim::ContentRenderers::ResourceRenderer.prepend(DecidimCfjContentReferencesScope::ResourceReference)
end
