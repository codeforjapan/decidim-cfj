# frozen_string_literal: true

# Checks the organization, the publication and the visibility for the viewer
# of a proposal, a meeting or a user referenced in content when the reference
# is rendered, as decidim/decidim#18228 does.
module DecidimCfjContentReferencesScope
  # The record of a GlobalID, when the reference is rendered.
  def self.resource(gid)
    record = GlobalID::Locator.locate(gid)
    record if in_organization?(record) && published_and_not_hidden?(record) && visible_to_viewer?(record)
  end

  # The user content is rendered for, kept by DecidimCfjStoreCurrentViewer.
  # Nobody is signed in outside a request.
  def self.viewer
    RequestStore.store[:current_user]
  end

  # Whether the viewer can see the record in its space, and the record itself
  # when it is a private meeting.
  def self.visible_to_viewer?(record)
    participable?(record) && visible_for_viewer?(record)
  end

  def self.participable?(record)
    return record.can_participate_in_space?(viewer) if record.respond_to?(:can_participate_in_space?)

    space = record.try(:participatory_space)
    space.blank? || space.try(:access_mode_visible?) || !space.respond_to?(:can_participate?) || space.can_participate?(viewer)
  end

  # A private meeting that is not transparent is visible to the users who can
  # visit it.
  def self.visible_for_viewer?(record)
    return record.visible_for?(viewer) if record.respond_to?(:visible_for?)
    return true unless record.try(:private_meeting?) && !record.transparent?

    viewer.present? && record.current_user_can_visit_meeting?(viewer)
  end

  # Whether the record belongs to the organization content is rendered for.
  # Nothing is rendered when the organization is not known.
  def self.in_organization?(record)
    organization = DecidimCfjBlobRendererScope::Current.organization
    return false if record.nil? || organization.nil?

    record.try(:organization) == organization
  end

  # Whether the record, its component and its space are published, and the
  # record is not hidden, blocked or deleted.
  def self.published_and_not_hidden?(record)
    component = record.try(:component)
    space = component&.participatory_space || record.try(:participatory_space)

    [component, record, space].all? { |item| published?(item) } && !hidden?(record)
  end

  def self.published?(record)
    record.blank? || !record.respond_to?(:published?) || record.published?
  end

  def self.hidden?(record)
    [:hidden?, :blocked?, :deleted?].any? { |name| record.respond_to?(name) && record.public_send(name) }
  end

  # Whether a reference that is not rendered stays in the editor without its
  # title, so that saving the form does not remove it. A reference in an
  # attribute, such as the href of a link, is not kept.
  def self.kept_in_editor?(gid, attribute: false)
    return false if attribute

    in_organization?(GlobalID::Locator.locate(gid))
  end

  # A reference that is not rendered in a plain text area is not kept.
  def self.kept_in_plain_text?(_gid)
    false
  end

  module MentionResource
    protected

    def replace_pattern(text, pattern, editor:)
      replace_pattern_by_context(text, pattern) do |resource_gid, context|
        resource = DecidimCfjContentReferencesScope.resource(resource_gid)

        if resource
          next render_resource_url(resource, editor:) if context.attribute?

          editor ? render_editor(resource_gid, resource) : render_resource_link(resource)
        elsif editor && DecidimCfjContentReferencesScope.kept_in_editor?(resource_gid, attribute: context.attribute?)
          next resource_gid if context.attribute?

          %(<span data-type="mentionResource" data-id="#{CGI.escapeHTML(resource_gid)}" data-label=""></span>)
        else
          ""
        end
      end
    end

    def replace_plain_text(text)
      text.gsub(self.class::GLOBAL_ID_REGEX) do |resource_gid|
        resource = DecidimCfjContentReferencesScope.resource(resource_gid)
        next presenter_for(resource).title if resource

        DecidimCfjContentReferencesScope.kept_in_plain_text?(resource_gid) ? resource_gid : ""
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

        if user
          next render_profile_path(user) if context.attribute?

          editor ? render_editor(user) : render_text(user)
        elsif editor && DecidimCfjContentReferencesScope.kept_in_editor?(user_gid, attribute: context.attribute?)
          next user_gid if context.attribute?

          %(<span data-type="mention" data-id="#{CGI.escapeHTML(user_gid)}" data-label=""></span>)
        else
          ""
        end
      end
    end

    def replace_plain_text(text)
      text.gsub(self.class::GLOBAL_ID_REGEX) do |user_gid|
        user = DecidimCfjContentReferencesScope.resource(user_gid)
        next presenter_for(user).nickname if user

        DecidimCfjContentReferencesScope.kept_in_plain_text?(user_gid) ? user_gid : ""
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

# Keeps the user of the request for the renderers, which are used from
# presenters, cells and models.
module DecidimCfjStoreCurrentViewer
  extend ActiveSupport::Concern

  included do
    around_action :cfj_with_current_viewer
  end

  private

  def cfj_with_current_viewer
    RequestStore.store[:current_user] = respond_to?(:current_user) ? current_user : nil
    yield
  ensure
    RequestStore.store[:current_user] = nil
  end
end

Rails.application.config.to_prepare do
  [Decidim::ApplicationController, Decidim::Admin::ApplicationController, Decidim::Api::ApplicationController].each do |controller|
    controller.include(DecidimCfjStoreCurrentViewer) unless controller.include?(DecidimCfjStoreCurrentViewer)
  end
  Decidim::ContentRenderers::MentionResourceRenderer.prepend(DecidimCfjContentReferencesScope::MentionResource)
  Decidim::ContentRenderers::UserRenderer.prepend(DecidimCfjContentReferencesScope::UserMention)
  Decidim::ContentRenderers::ResourceRenderer.prepend(DecidimCfjContentReferencesScope::ResourceReference)
end
