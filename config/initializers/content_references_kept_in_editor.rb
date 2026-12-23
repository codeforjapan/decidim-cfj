# frozen_string_literal: true

# Keeps more of the references that are not rendered where content is edited,
# so that saving the form does not remove them. decidim/decidim#18228 keeps
# them only in the text of the editor. This also keeps them:
#
# - in an attribute of the editor, such as the href of a link
# - when the component or the space of the record is in the trash
# - in a plain text area, whose content is saved like the one of the editor
module DecidimCfjContentReferencesKeptInEditor
  def kept_in_editor?(gid, **)
    organization = DecidimCfjBlobRendererScope::Current.organization
    record = GlobalID::Locator.locate(gid)
    return false if record.nil? || organization.nil?

    record.try(:organization) == organization || trashed_organization_of(record) == organization
  end

  def kept_in_plain_text?(gid)
    DecidimCfjBlobRendererScope::Current.editor.present? && kept_in_editor?(gid)
  end

  # The organization of a record whose component or space is in the trash.
  def trashed_organization_of(record)
    component_id = record.try(:decidim_component_id)
    component = Decidim::Component.unscoped.find_by(id: component_id) if component_id
    space_class = component&.participatory_space_type&.safe_constantize
    return unless space_class

    space_class.unscoped.find_by(id: component.participatory_space_id)&.organization
  end
end

Rails.application.config.to_prepare do
  DecidimCfjContentReferencesScope.singleton_class.prepend(DecidimCfjContentReferencesKeptInEditor)
end
