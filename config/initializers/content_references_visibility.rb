# frozen_string_literal: true

# Renders a reference in content (a proposal, a meeting, a user, an attachment)
# only when the record belongs to the current organization and the current
# user can see it. The conditions are the ones of decidim/decidim#18228, so
# this file can be removed when the Decidim version includes it.
module DecidimCfjContentVisibility
  module_function

  def viewer
    RequestStore.store[:current_user]
  end

  def organization
    DecidimCfjBlobRendererScope::Current.organization
  end

  # The record of a GlobalID, when it can be rendered. The organization is
  # not known outside a request, where any organization is accepted.
  def resource(gid)
    record = GlobalID::Locator.locate(gid)
    return unless record && visible?(record)
    return unless organization.nil? || organization_of(record) == organization

    record
  end

  # Whether a reference that is not rendered stays in the editor, so that
  # saving the form does not remove it.
  def kept_in_editor?(gid)
    record = GlobalID::Locator.locate(gid)
    record.present? && (organization.nil? || organization_of(record) == organization)
  end

  def organization_of(record)
    return record if record.is_a?(Decidim::Organization)

    record.respond_to?(:organization) ? record.organization : nil
  end

  def visible?(record)
    record = record.attached_to if record.is_a?(Decidim::Attachment)
    return false if record.blank?

    published_and_not_hidden?(record) && participable?(record) && visible_for_viewer?(record)
  end

  def published_and_not_hidden?(record)
    record = record.attached_to if record.is_a?(Decidim::Attachment)
    return false if record.blank?

    component = record.try(:component)
    space = component&.participatory_space || record.try(:participatory_space)

    published?(component) && published?(record) && !hidden?(record) && published?(space)
  end

  def published?(record)
    record.blank? || !record.respond_to?(:published?) || record.published?
  end

  def hidden?(record)
    return true if record.respond_to?(:hidden?) && record.hidden?
    return true if record.respond_to?(:blocked?) && record.blocked?

    record.respond_to?(:deleted?) && record.deleted?
  end

  def participable?(record)
    return record.can_participate_in_space?(viewer) if record.respond_to?(:can_participate_in_space?)
    return true if open_space?(record)
    return record.can_participate?(viewer) if record.respond_to?(:can_participate?)

    space = record.try(:component)&.participatory_space || record.try(:participatory_space)
    space.blank? || open_space?(space) || !space.respond_to?(:can_participate?) || space.can_participate?(viewer)
  end

  def open_space?(space)
    space.respond_to?(:access_mode_visible?) && space.access_mode_visible?
  end

  # A private meeting that is not transparent is visible to the users who can
  # visit it.
  def visible_for_viewer?(record)
    return record.visible_for?(viewer) if record.respond_to?(:visible_for?)
    return true unless record.respond_to?(:private_meeting?) && record.private_meeting? && !record.transparent?

    viewer.present? && record.current_user_can_visit_meeting?(viewer)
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

module DecidimCfjMentionResourceVisibility
  protected

  def replace_pattern(text, pattern, editor:)
    replace_pattern_by_context(text, pattern) do |resource_gid, context|
      resource = DecidimCfjContentVisibility.resource(resource_gid)

      if resource.present?
        next render_resource_url(resource, editor:) if context.attribute?

        editor ? render_editor(resource_gid, resource) : render_resource_link(resource)
      elsif editor && !context.attribute? && DecidimCfjContentVisibility.kept_in_editor?(resource_gid)
        %(<span data-type="mentionResource" data-id="#{CGI.escapeHTML(resource_gid.to_s)}" data-label=""></span>)
      else
        ""
      end
    end
  end

  def replace_plain_text(text)
    text.gsub(self.class::GLOBAL_ID_REGEX) do
      resource = DecidimCfjContentVisibility.resource(Regexp.last_match[0])
      resource ? presenter_for(resource).title : ""
    rescue ActiveRecord::RecordNotFound
      ""
    end
  end
end

module DecidimCfjUserMentionVisibility
  protected

  def replace_pattern(text, pattern, editor:)
    replace_pattern_by_context(text, pattern) do |user_gid, context|
      user = DecidimCfjContentVisibility.resource(user_gid)

      if user.present?
        next render_profile_path(user) if context.attribute?

        editor ? render_editor(user) : render_text(user)
      elsif editor && !context.attribute? && DecidimCfjContentVisibility.kept_in_editor?(user_gid)
        %(<span data-type="mention" data-id="#{CGI.escapeHTML(user_gid.to_s)}" data-label=""></span>)
      else
        ""
      end
    end
  end

  def replace_plain_text(text)
    text.gsub(self.class::GLOBAL_ID_REGEX) do
      user = DecidimCfjContentVisibility.resource(Regexp.last_match[0])
      user ? presenter_for(user).nickname : ""
    rescue ActiveRecord::RecordNotFound
      ""
    end
  end
end

module DecidimCfjResourceReferenceVisibility
  def render(_options = nil)
    replace_pattern_by_context(content, regex, on_missing: proc { |match, _| "~#{match.split("/").last}" }) do |resource_gid, context|
      resource = DecidimCfjContentVisibility.resource(resource_gid)
      next "" unless resource

      context.attribute? ? resource_attribute_value(resource) : resource.presenter.display_mention
    end
  end
end

Rails.application.config.to_prepare do
  Decidim::ContentRenderers::MentionResourceRenderer.prepend(DecidimCfjMentionResourceVisibility)
  Decidim::ContentRenderers::UserRenderer.prepend(DecidimCfjUserMentionVisibility)
  Decidim::ContentRenderers::ResourceRenderer.prepend(DecidimCfjResourceReferenceVisibility)

  [Decidim::ApplicationController, Decidim::Admin::ApplicationController, Decidim::Api::ApplicationController].each do |controller|
    controller.include(DecidimCfjStoreCurrentViewer) unless controller.include?(DecidimCfjStoreCurrentViewer)
  end
end
