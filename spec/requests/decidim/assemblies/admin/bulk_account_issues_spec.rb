# frozen_string_literal: true

require "rails_helper"

# アセンブリ管理画面の一括アカウント発行（Decidim::Assemblies::Admin::BulkAccountIssuesController)
RSpec.describe "Decidim::Assemblies::Admin BulkAccountIssuesController" do
  include Devise::Test::IntegrationHelpers

  let(:organization) { create(:organization, tos_version: Time.current) }
  let!(:assembly) do
    create(:assembly, organization:, slug: "a-high", access_mode: :restricted, has_members: true)
  end
  let!(:settings) do
    Decidim::BulkUserImportSetting.create!(organization:, email_domain: "example.test", enabled: true)
  end
  let(:admin_user) { create(:user, :admin, :confirmed, organization:) }
  # 0.32 で decidim の全 URL に /:locale が付いた。ロケール無しの管理画面パスは
  # decidim-core の get "/admin/*rest" に捕まって 301 されるため、組織のデフォルト
  # ロケールを前置する。
  let(:locale_prefix) { "/#{organization.default_locale}" }
  let(:new_path) { "#{locale_prefix}/admin/assemblies/#{assembly.slug}/bulk_account_issue/new" }
  let(:create_path) { "#{locale_prefix}/admin/assemblies/#{assembly.slug}/bulk_account_issue" }
  let(:params) { { bulk_account_issue: { participant_count: 2, admin_count: 1 } } }

  before { host! organization.host }

  def issued_users
    Decidim::User.where(organization:).where("nickname LIKE ?", "a-high-%")
  end

  # サイドメニュー「アカウント一括発行」の表示条件（MVP）:
  # /system でこの組織の発行が有効 かつ スペースが非公開、の両方を満たすときだけ表示する。
  # メニュー（admin_assembly_menu）を描画する任意の管理ページで確認できる（ここでは添付ファイル一覧）。
  describe "menu visibility" do
    let(:menu_page_path) { "#{locale_prefix}/admin/assemblies/#{assembly.slug}/attachments" }

    before { sign_in admin_user }

    it "shows the menu item when the organization is enabled and the space is private" do
      get menu_page_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(new_path)
    end

    context "when the assembly is not a private space" do
      before { assembly.update!(access_mode: :open) }

      it "hides the menu item" do
        get menu_page_path

        expect(response).to have_http_status(:ok)
        expect(response.body).not_to include(new_path)
      end
    end

    context "when issuing is disabled for the organization" do
      before { settings.update!(enabled: false) }

      it "hides the menu item" do
        get menu_page_path

        expect(response).to have_http_status(:ok)
        expect(response.body).not_to include(new_path)
      end
    end

    # MenuItem#visible? は if: が nil のとき「条件指定なし＝表示」と解釈するため、
    # 設定レコードが無い組織で find_by → nil が漏れると全表示になる（過去の不具合の回帰テスト）。
    context "when the organization has no settings record" do
      before { settings.destroy! }

      it "hides the menu item" do
        get menu_page_path

        expect(response).to have_http_status(:ok)
        expect(response.body).not_to include(new_path)
      end
    end

    # マルチテナント: 他組織で有効になっていても、この組織には漏れないこと（逆方向も確認する）。
    context "when only another organization has issuing enabled" do
      let(:other_organization) { create(:organization, tos_version: Time.current) }

      before do
        settings.destroy!
        Decidim::BulkUserImportSetting.create!(organization: other_organization,
                                               email_domain: "other.test", enabled: true)
      end

      it "hides the menu item in this organization" do
        get menu_page_path

        expect(response).to have_http_status(:ok)
        expect(response.body).not_to include(new_path)
      end

      it "still shows the menu item in the enabled organization" do
        other_assembly = create(:assembly, organization: other_organization, slug: "b-high",
                                           access_mode: :restricted, has_members: true)
        other_admin = create(:user, :admin, :confirmed, organization: other_organization)

        host! other_organization.host
        sign_in other_admin
        get "#{locale_prefix}/admin/assemblies/#{other_assembly.slug}/attachments"

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("#{locale_prefix}/admin/assemblies/b-high/bulk_account_issue/new")
      end
    end
  end

  describe "GET new" do
    context "without a signed in user" do
      it "redirects to the sign in page" do
        get new_path

        expect(response).to redirect_to("#{locale_prefix}/users/sign_in")
      end
    end

    context "with a regular user" do
      before { sign_in create(:user, :confirmed, organization:) }

      it "redirects to a routable path instead of rendering the form" do
        get new_path

        expect(response).to have_http_status(:redirect)
        expect { get(response.location) }.not_to raise_error
      end
    end

    context "with a space admin who is not an organization admin" do
      let(:space_admin) { create(:user, :confirmed, :admin_terms_accepted, organization:) }

      before do
        create(:assembly_user_role, user: space_admin, assembly:, role: :admin)
        sign_in space_admin
      end

      it "does not let them reach the form" do
        get new_path

        expect(response).to redirect_to(decidim_admin.root_path)
      end
    end

    context "with an organization admin" do
      before { sign_in admin_user }

      it "renders the form with the next ids and the domain" do
        get new_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("a-high-001")
        expect(response.body).to include("a-high-a001")
        expect(response.body).to include("example.test")
      end

      it "marks the form so that its button stays disabled until the download starts" do
        get new_path

        expect(response.body).to include('data-download-form="download_token"')
        expect(response.body).to include('name="download_token"')
        expect(response.body).to include("decidim_cfj_download_form")
      end

      it "keeps the assembly admin sidebar" do
        get new_path

        %w(components user_roles moderations members share_tokens).each do |section|
          expect(response.body).to include("/admin/assemblies/#{assembly.slug}/#{section}")
        end
      end

      context "when issuing is disabled for the organization" do
        before { settings.update!(enabled: false) }

        it "redirects to the assemblies list with an explanation" do
          get new_path

          expect(response).to redirect_to("#{locale_prefix}/admin/assemblies")
          expect(flash[:alert]).to be_present
        end
      end

      context "when the assembly is not a private space" do
        before { assembly.update!(access_mode: :open) }

        it "redirects to the assemblies list with an explanation" do
          get new_path

          expect(response).to redirect_to("#{locale_prefix}/admin/assemblies")
          expect(flash[:alert]).to be_present
        end
      end

      # 他組織の設定が current_organization の判定に漏れて有効化されないこと。
      context "when issuing is enabled only for another organization" do
        before do
          settings.destroy!
          Decidim::BulkUserImportSetting.create!(organization: create(:organization, tos_version: Time.current),
                                                 email_domain: "other.test", enabled: true)
        end

        it "redirects to the assemblies list with an explanation" do
          get new_path

          expect(response).to redirect_to("#{locale_prefix}/admin/assemblies")
          expect(flash[:alert]).to be_present
        end
      end
    end
  end

  describe "POST create" do
    context "with an organization admin" do
      before { sign_in admin_user }

      it "issues the accounts and returns the credentials as a CSV" do
        expect { post(create_path, params:) }.to change(Decidim::User, :count).by(3)

        expect(response).to have_http_status(:ok)
        expect(response.content_type).to include("text/csv")
        expect(response.body).to include("a-high-001")
        expect(response.body).to include("a-high-002")
        expect(response.body).to include("a-high-a001")
        expect(response.body).to include("・") # フリガナ列
        expect(response.headers["Cache-Control"]).to include("no-store")
      end

      it "sets a cookie named after the download token so the form can enable its button again" do
        post create_path, params: params.merge(download_token: "lq3k9-4fz1")

        expect(response.cookies["download_token_lq3k9-4fz1"]).to eq("1")
      end

      # A background tab may poll only once a minute.
      it "keeps the download cookie well past a throttled poll" do
        post create_path, params: params.merge(download_token: "lq3k9-4fz1")

        cookie = Array(response.headers["Set-Cookie"]).join("\n").lines.find { |line| line.start_with?("download_token_") }
        expect(Time.zone.parse(cookie[/expires=([^;]+)/i, 1])).to be > 30.minutes.from_now
      end

      it "does not set a cookie for a malformed download token" do
        post create_path, params: params.merge(download_token: "a;b")

        expect(response.cookies.keys).not_to include(a_string_starting_with("download_token"))
      end

      it "links the accounts to the space" do
        post(create_path, params:)

        users = issued_users
        expect(Decidim::ParticipatorySpace::Member.where(user: users, participatory_space: assembly).count).to eq(3)
        expect(Decidim::AssemblyUserRole.where(user: users, assembly:, role: "admin").count).to eq(1)
        users.each { |user| expect(assembly.can_participate?(user)).to be(true) }
      end

      it "records the issue in the admin log and renders it" do
        post(create_path, params:)

        log = Decidim::ActionLog.find_by(action: "bulk_account_issue")
        expect(log).to be_present
        expect(log.resource).to eq(assembly)
        expect(log.extra["created"]).to eq(3)

        get "#{locale_prefix}/admin/logs"
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("bulk-issued accounts")
      end

      it "does not enqueue any email" do
        expect { post(create_path, params:) }.not_to have_enqueued_job(ActionMailer::MailDeliveryJob)
      end

      it "rejects zero accounts" do
        post create_path, params: { bulk_account_issue: { participant_count: 0, admin_count: 0 } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(issued_users.count).to eq(0)
      end

      it "rejects negative counts" do
        post create_path, params: { bulk_account_issue: { participant_count: -1, admin_count: 2 } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(issued_users.count).to eq(0)
      end

      it "rejects more than the per-request cap" do
        post create_path, params: { bulk_account_issue: { participant_count: 60, admin_count: 41 } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(issued_users.count).to eq(0)
      end

      context "when the slug is longer than the id budget allows" do
        let!(:assembly) do
          create(:assembly, organization:, slug: "a" * 16, access_mode: :restricted, has_members: true)
        end
        let(:create_path) { "#{locale_prefix}/admin/assemblies/#{assembly.slug}/bulk_account_issue" }

        it "rejects the request" do
          post(create_path, params:)

          expect(response).to have_http_status(:unprocessable_content)
          expect(Decidim::User.where(organization:).where("nickname LIKE ?", "aaaa%").count).to eq(0)
        end
      end

      context "when the organization has no tos_version" do
        before do
          # 組織ファクトリは after(:create) で必ず tos_version を設定するため直接消す
          Decidim::Organization.where(id: organization.id).update_all(tos_version: nil) # rubocop:disable Rails/SkipsModelValidations
        end

        it "rejects the request instead of creating users that count as not having accepted the TOS" do
          post(create_path, params:)

          expect(response).to have_http_status(:unprocessable_content)
          expect(issued_users.count).to eq(0)
        end
      end
    end

    context "when issuing is disabled for the organization" do
      before do
        settings.update!(enabled: false)
        sign_in admin_user
      end

      it "does not create any user" do
        post(create_path, params:)

        expect(response).to have_http_status(:redirect)
        expect(issued_users.count).to eq(0)
      end
    end

    # 二重送信（結果CSVのダウンロードでは画面が遷移しないため起こりやすい）で採番が衝突しないこと。
    context "when another issue is already running for the organization" do
      include_context "with another bulk issue running"

      before { sign_in admin_user }

      it "redirects back to the form without creating any user" do
        with_lock_held_elsewhere(organization) do
          post(create_path, params:)

          expect(response).to redirect_to(new_path)
          expect(flash[:alert]).to be_present
          expect(issued_users.count).to eq(0)
        end
      end
    end

    # 他組織で有効でも、この組織では発行できないこと（設定の組織スコープの検証）。
    context "when issuing is enabled only for another organization" do
      before do
        settings.destroy!
        Decidim::BulkUserImportSetting.create!(organization: create(:organization, tos_version: Time.current),
                                               email_domain: "other.test", enabled: true)
        sign_in admin_user
      end

      it "does not create any user" do
        post(create_path, params:)

        expect(response).to have_http_status(:redirect)
        expect(issued_users.count).to eq(0)
      end
    end

    context "with a space admin who is not an organization admin" do
      let(:space_admin) { create(:user, :confirmed, :admin_terms_accepted, organization:) }

      before do
        create(:assembly_user_role, user: space_admin, assembly:, role: :admin)
        sign_in space_admin
      end

      it "cannot issue accounts" do
        post(create_path, params:)

        expect(response).to redirect_to(decidim_admin.root_path)
        expect(issued_users.count).to eq(0)
      end
    end

    context "with a user manager" do
      before { sign_in create(:user, :user_manager, :confirmed, organization:) }

      it "cannot issue accounts" do
        post(create_path, params:)

        expect(response).to have_http_status(:redirect)
        expect(issued_users.count).to eq(0)
      end
    end

    context "with an admin of another organization" do
      let(:other_organization) { create(:organization, tos_version: Time.current) }
      let(:other_admin) { create(:user, :admin, :confirmed, organization: other_organization) }

      before { sign_in other_admin }

      it "cannot issue accounts in this organization" do
        post(create_path, params:)

        expect(response).to have_http_status(:redirect)
        expect(issued_users.count).to eq(0)
      end
    end

    context "without a signed in user" do
      it "does not create any user" do
        post(create_path, params:)

        expect(response).to have_http_status(:redirect)
        expect(issued_users.count).to eq(0)
      end
    end
  end
end
