# frozen_string_literal: true

require "rails_helper"
require "decidim/forms/test/factories"
require "decidim/meetings/test/factories"
require "decidim/surveys/test/factories"

RSpec.describe "Private downloads of attachments", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:organization) { create(:organization) }
  let(:other_organization) { create(:organization) }
  let(:process) { create(:participatory_process, :published, organization:) }
  let(:user) { create(:user, :confirmed, organization:) }
  let(:other_user) { create(:user, :confirmed, organization:) }
  let(:attachment) { create(:attachment, :with_pdf, attached_to:) }

  before { host! organization.host }

  describe "of a response to a questionnaire" do
    let(:component) { create(:surveys_component, :published, participatory_space: process) }
    let(:survey) { create(:survey, :published, component:) }
    let(:question) { create(:questionnaire_question, questionnaire: survey.questionnaire, question_type: :files) }
    let(:attached_to) { create(:response, questionnaire: survey.questionnaire, question:, user:, body: nil) }

    it "has the URL of the private download" do
      expect(attachment.url).to include("/private_downloads/")
    end

    it "has an absolute URL for the files that are exported" do
      expect(attachment.url(host: organization.host)).to start_with("http://#{organization.host}/private_downloads/")
    end

    it "exports the absolute URL" do
      attachment

      expect(Decidim::Forms::UserResponsesSerializer.new(Decidim::Forms::Response.where(id: attached_to.id)).serialize.values.flatten)
        .to include(a_string_starting_with("http://#{organization.host}/private_downloads/"))
    end

    it "links to the absolute URL in the PDF of the responses" do
      attachment
      exporter = Decidim::Exporters::FormPDF.new(Decidim::Forms::QuestionnaireUserResponses.for(survey.questionnaire), Decidim::Forms::UserResponsesSerializer)
      exporter.export
      links = exporter.send(:document).pages.flat_map { |page| page[:Annots].to_a.filter_map { |annotation| annotation[:A]&.[](:URI) } }

      expect(links).to eq([attachment.url(host: organization.host)])
    end

    it "is not served to a visitor" do
      get attachment.url

      expect(response).to redirect_to(%r{/users/sign_in})
    end

    it "is served to the author of the response" do
      sign_in user
      get attachment.url

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to eq("application/pdf")
    end

    it "is not served to another user" do
      sign_in other_user
      get attachment.url

      expect(response).to have_http_status(:not_found)
    end

    it "is served to an administrator of the organization" do
      sign_in create(:user, :admin, :confirmed, organization:)
      get attachment.url

      expect(response).to have_http_status(:ok)
    end

    context "when the user is a scoped admin of Decidim Awesome in the current request" do
      before { Decidim::User.awesome_admins_for_current_scope = [other_user.id] }

      after { Decidim::User.awesome_admins_for_current_scope = nil }

      it "is not authorized as an administrator of the organization" do
        expect(attachment.private_download_authorized?(other_user, :file)).to be(false)
      end
    end

    it "is served to a collaborator of the space" do
      sign_in create(:process_collaborator, :confirmed, participatory_process: process)
      get attachment.url

      expect(response).to have_http_status(:ok)
    end

    it "is not served to an administrator of another organization" do
      sign_in create(:user, :admin, :confirmed, organization: other_organization)
      get attachment.url

      expect(response).not_to have_http_status(:ok)
    end
  end

  describe "of a meeting" do
    let(:component) { create(:meeting_component, :published, participatory_space: process) }
    let(:attached_to) { create(:meeting, :published, component:) }

    it "has the URL of the file" do
      expect(attachment.url).not_to include("/private_downloads/")
    end

    context "when the meeting is private" do
      let(:attached_to) { create(:meeting, :published, component:, private_meeting: true, transparent: false) }

      it "has the URL of the private download" do
        expect(attachment.url).to include("/private_downloads/")
      end

      it "is not served to a visitor" do
        get attachment.url

        expect(response).to redirect_to(%r{/users/sign_in})
      end

      it "is not served to a user who is not registered in the meeting" do
        sign_in other_user
        get attachment.url

        expect(response).not_to have_http_status(:ok)
      end

      it "is served to a user who is registered in the meeting" do
        create(:registration, meeting: attached_to, user:)
        sign_in user
        get attachment.url

        expect(response).to have_http_status(:ok)
      end

      it "is served to an administrator of the organization" do
        sign_in create(:user, :admin, :confirmed, organization:)
        get attachment.url

        expect(response).to have_http_status(:ok)
      end

      it "is not served to an administrator of another organization" do
        sign_in create(:user, :admin, :confirmed, organization: other_organization)
        get attachment.url

        expect(response).not_to have_http_status(:ok)
      end
    end

    context "when the meeting is private and not published" do
      let(:attached_to) { create(:meeting, component:, private_meeting: true, transparent: false) }

      it "is served to an administrator of the space" do
        sign_in create(:process_admin, :confirmed, participatory_process: process)
        get attachment.url

        expect(response).to have_http_status(:ok)
      end

      it "is served to a collaborator of the space" do
        sign_in create(:process_collaborator, :confirmed, participatory_process: process)
        get attachment.url

        expect(response).to have_http_status(:ok)
      end

      it "is not served to an evaluator of the space" do
        sign_in create(:process_evaluator, :confirmed, participatory_process: process)
        get attachment.url

        expect(response).not_to have_http_status(:ok)
      end

      it "is not served to a user who is registered in the meeting" do
        create(:registration, meeting: attached_to, user:)
        sign_in user
        get attachment.url

        expect(response).not_to have_http_status(:ok)
      end

      context "when the user is a scoped admin of Decidim Awesome in the current request" do
        before { Decidim::User.awesome_admins_for_current_scope = [other_user.id] }

        after { Decidim::User.awesome_admins_for_current_scope = nil }

        it "is not authorized as an administrator of the organization" do
          expect(attachment.private_download_authorized?(other_user, :file)).to be(false)
        end
      end
    end

    context "when the meeting is private and transparent" do
      let(:attached_to) { create(:meeting, :published, component:, private_meeting: true, transparent: true) }

      it "has the URL of the file" do
        expect(attachment.url).not_to include("/private_downloads/")
      end
    end

    context "when the meeting is in a restricted space" do
      let(:process) { create(:participatory_process, :published, :restricted, organization:) }

      it "has the URL of the private download" do
        expect(attachment.url).to include("/private_downloads/")
      end

      it "is not served to a user who is not a member of the space" do
        sign_in other_user
        get attachment.url

        expect(response).to have_http_status(:not_found)
      end

      it "is served to a member of the space" do
        create(:member, user:, participatory_space: process)
        sign_in user
        get attachment.url

        expect(response).to have_http_status(:ok)
      end
    end
  end
end
