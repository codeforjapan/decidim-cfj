# frozen_string_literal: true

require "rails_helper"

describe "References in content shown to other users afterwards" do
  subject(:rendered) { Decidim::ContentProcessor.render_without_format(content, links: false) }

  let(:organization) { create(:organization) }
  let(:member) { create(:user, :confirmed, organization:) }
  let(:process) { create(:participatory_process, :restricted, organization:) }
  let(:proposal) { create(:proposal, component: create(:proposal_component, participatory_space: process), title: { en: "The title" }) }
  let(:content) { "See #{proposal.to_global_id}" }

  before do
    create(:member, user: member, participatory_space: process)
    DecidimCfjBlobRendererScope::Current.organization = organization
    RequestStore.store[:current_user] = member
  end

  after do
    DecidimCfjBlobRendererScope::Current.reset
    RequestStore.store[:current_user] = nil
  end

  it { is_expected.to include("The title") }

  context "with a cell that is cached" do
    subject(:rendered) { cell_class.new(content).call(:show) }

    let(:store) { ActiveSupport::Cache::MemoryStore.new }
    let(:cell_class) do
      cache_store = store

      stub_const("CachedCell", Class.new(Decidim::ViewModel) do
        cache(:show) { "key" }

        define_method(:cache_store) { cache_store }

        def self.controller_path
          "cached_cell"
        end

        def show
          Decidim::ContentProcessor.render_without_format(model, links: false)
        end

        private

        def perform_caching?
          true
        end
      end)
    end

    it { is_expected.to include("The title") }

    it "is not cached for a visitor" do
      rendered
      RequestStore.store[:current_user] = nil

      expect(cell_class.new(content).call(:show)).to eq("See ")
    end

    it "renders for the user of the request afterwards" do
      rendered
      expect(RequestStore.store[:current_user]).to eq(member)
    end

    context "when the reference is rendered in a cell inside it" do
      subject(:rendered) { outer_class.new(content).call(:show) }

      let(:outer_class) do
        cache_store = store
        inner_class = cell_class

        stub_const("OuterCell", Class.new(Decidim::ViewModel) do
          cache(:show) { "outer" }

          define_method(:cache_store) { cache_store }
          define_method(:show) { inner_class.new(model).call(:show) }

          def self.controller_path
            "outer_cell"
          end

          private

          def perform_caching?
            true
          end
        end)
      end

      it "is not cached for a visitor" do
        rendered
        RequestStore.store[:current_user] = nil

        expect(outer_class.new(content).call(:show)).to eq("See ")
      end
    end

    context "when a cell inside it fails before the reference is rendered" do
      subject(:rendered) { outer_class.new(content).call(:show) }

      let(:failing_class) do
        cache_store = store

        stub_const("FailingCell", Class.new(Decidim::ViewModel) do
          cache(:show) { "failing" }

          define_method(:cache_store) { cache_store }

          def self.controller_path
            "failing_cell"
          end

          def show
            raise ArgumentError
          end

          private

          def perform_caching?
            true
          end
        end)
      end

      let(:outer_class) do
        cache_store = store
        inner_class = failing_class

        stub_const("OuterCell", Class.new(Decidim::ViewModel) do
          cache(:show) { "outer" }

          define_method(:cache_store) { cache_store }
          define_method(:show) do
            begin
              inner_class.new(model).call(:show)
            rescue ArgumentError
              nil
            end
            Decidim::ContentProcessor.render_without_format(model, links: false)
          end

          def self.controller_path
            "outer_cell"
          end

          private

          def perform_caching?
            true
          end
        end)
      end

      it "is not cached for a visitor" do
        expect(rendered).to include("The title")
        RequestStore.store[:current_user] = nil

        expect(outer_class.new(content).call(:show)).to eq("See ")
      end
    end

    context "when a visitor can see the reference" do
      let(:process) { create(:participatory_process, organization:) }

      it "is cached" do
        rendered

        expect(cell_class.new("Other content").call(:show)).to eq(rendered)
      end
    end
  end

  it "is used by the cells of Decidim" do
    expect(Decidim::Comments::CommentCell.instance_method(:fetch_from_cache_for).owner).to eq(DecidimCfjContentReferencesCachedViewer::Cell)
  end

  context "with the fields of a resource that are indexed for the search" do
    subject(:rendered) { Decidim::Meetings::Meeting.search_resource_fields_mapper.mapped(meeting)[:i18n]["en"].values.join(" ") }

    let(:public_process) { create(:participatory_process, organization:) }
    let(:meeting) { create(:meeting, :published, component: create(:meeting_component, participatory_space: public_process), description: { en: content }) }

    it { is_expected.not_to include("The title") }
  end
end
