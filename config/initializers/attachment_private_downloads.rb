# frozen_string_literal: true

# Serves the files attached to a response to a questionnaire and to a private
# meeting through the private download, as decidim/decidim#18228 does.
module DecidimCfjAttachmentPrivateDownload
  # host - The host for an absolute URL, which is needed outside a request,
  #        such as in the files that are exported.
  def url(host: nil)
    return super() unless host.present? && file? && private_download_required?

    Decidim::Core::Engine.routes.url_helpers.private_download_url(
      Decidim::PrivateDownload.for(self, attachment_name: :file).token,
      host:,
      protocol: Decidim::UrlOptionResolver.new.protocol
    )
  end

  def private_download_authorized?(user, requested_attachment_name)
    return false unless requested_attachment_name.to_s == "file"
    return attached_to.private_download_authorized?(user, requested_attachment_name) if attached_to.respond_to?(:private_download_authorized?)

    super
  end

  def private_download_required?
    return true if attached_to.respond_to?(:private_download_required?) && attached_to.private_download_required?

    super
  end
end

module DecidimCfjPrivateDownloadSpace
  # The administrators of the organization. The admin column is read as it
  # is, so the scoped admins of Decidim Awesome are not included.
  def self.organization_admin?(user, organization)
    user["admin"].present? && user.organization == organization
  end

  # The users who manage a space: its administrators and the given roles.
  def self.managed_by?(space, user, roles: [:collaborator, :evaluator])
    return false unless space.respond_to?(:admins)

    space.admins.exists?(id: user.id) ||
      (space.respond_to?(:user_roles) && space.user_roles.exists?(user:, role: roles))
  end
end

module DecidimCfjResponsePrivateDownload
  # The author of the response, the administrators of the organization and
  # the users who manage the space of the questionnaire.
  def private_download_authorized?(user, requested_attachment_name)
    return false unless requested_attachment_name.to_s == "file"
    return false if user.blank?
    return true if self.user.present? && self.user == user
    return true if DecidimCfjPrivateDownloadSpace.organization_admin?(user, organization)

    DecidimCfjPrivateDownloadSpace.managed_by?(questionnaire&.questionnaire_for.try(:component)&.participatory_space, user)
  end

  def private_download_required?
    true
  end
end

module DecidimCfjMeetingPrivateDownload
  def private_download_required?
    private_meeting? && !transparent?
  end

  # The users who can visit the meeting, in a space they can take part in.
  # The administrators and the collaborators of the space can download it even
  # before the meeting is published.
  def private_download_authorized?(user, requested_attachment_name)
    return false unless requested_attachment_name.to_s == "file"
    return false if user.blank?
    return false unless user.organization == organization
    return true if DecidimCfjPrivateDownloadSpace.organization_admin?(user, organization)
    return true if DecidimCfjPrivateDownloadSpace.managed_by?(participatory_space, user, roles: [:collaborator])
    # Meeting.visible_for accepts every meeting for a scoped admin of Decidim
    # Awesome, whose admin? is true only while a request of the admin runs.
    return false if user.admin?
    return false unless can_participate_in_space?(user)

    current_user_can_visit_meeting?(user)
  end
end

# The URLs in the exported files are absolute.
module DecidimCfjUserResponsesSerializerAttachmentUrl
  private

  def normalize_attachments(response)
    return if response.attachments.blank?

    host = response.organization&.host
    response.attachments.map { |attachment| attachment.url(host:) }
  end
end

module DecidimCfjDownloadYourDataUserResponsesSerializerAttachmentUrl
  private

  def attachments_for(resource)
    return if resource.attachments.blank?

    host = resource.organization&.host
    resource.attachments.map { |attachment| attachment.url(host:) }
  end
end

module DecidimCfjFormPdfAttachmentUrl
  protected

  def add_response_body(response)
    return super if response.body.has_key?(:string) || response.attachments.none?

    host = response.response.organization&.host
    composer.list(marker_type: :disc) do |sub_list|
      response.attachments.each do |attachment|
        sub_list.formatted_text(
          [{ link: attachment.url(host:),
             text: translated_attribute(attachment.title).presence ||
               I18n.t("download_attachment", scope: "decidim.forms.questionnaire_response_presenter"),
             style: :link },
           " (#{attachment.file_type} #{number_to_human_size(attachment.file_size)})"],
          style: :file_info
        )
      end
    end
  end
end

Rails.application.config.to_prepare do
  Decidim::Attachment.prepend(DecidimCfjAttachmentPrivateDownload)
  Decidim::Forms::Response.prepend(DecidimCfjResponsePrivateDownload)
  Decidim::Meetings::Meeting.prepend(DecidimCfjMeetingPrivateDownload)
  Decidim::Forms::UserResponsesSerializer.prepend(DecidimCfjUserResponsesSerializerAttachmentUrl)
  Decidim::Forms::DownloadYourDataUserResponsesSerializer.prepend(DecidimCfjDownloadYourDataUserResponsesSerializerAttachmentUrl)
  Decidim::Exporters::FormPDF.prepend(DecidimCfjFormPdfAttachmentUrl)
end
