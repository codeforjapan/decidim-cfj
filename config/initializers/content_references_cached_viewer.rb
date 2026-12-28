# frozen_string_literal: true

# decidim/decidim#18228 renders the references in content for the user of the
# request. What is rendered once and shown to other users afterwards must not
# depend on that user:
#
# - A cell is not cached when it renders a reference that a visitor cannot see.
# - The fields that are indexed for the search are rendered as a visitor.
module DecidimCfjContentReferencesCachedViewer
  def self.without_viewer
    previous = RequestStore.store[:current_user]
    RequestStore.store[:current_user] = nil
    yield
  ensure
    RequestStore.store[:current_user] = previous
  end

  # Runs the block and tells whether what it rendered depends on the viewer.
  # A cell rendered inside the block tells the cell around it.
  def self.tracking
    current = DecidimCfjBlobRendererScope::Current
    previous = current.viewer_dependent
    current.viewer_dependent = false
    result = yield
    [result, current.viewer_dependent]
  ensure
    # Also when the block fails, as the cell around it can rescue the error.
    current.viewer_dependent ||= previous
  end

  module Visibility
    def visible_to_viewer?(record)
      visible = super
      current = DecidimCfjBlobRendererScope::Current
      unless current.viewer_dependent
        public = viewer.nil? ? visible : DecidimCfjContentReferencesCachedViewer.without_viewer { super(record) }
        current.viewer_dependent = !public
      end
      visible
    end
  end

  # Replaces the one of Cell::Caching::Notifications, which Decidim::ViewModel
  # includes. It is prepended to Decidim::ViewModel itself, so that it does not
  # depend on the order in which the classes are loaded.
  module Cell
    def fetch_from_cache_for(key, options, &)
      ActiveSupport::Notifications.instrument("read_fragment.cells", key:) do
        cached = cache_store.read(key, options)
        next cached unless cached.nil?

        ActiveSupport::Notifications.instrument("write_fragment.cells", key:) do
          content, dependent = DecidimCfjContentReferencesCachedViewer.tracking(&)
          cache_store.write(key, content, options) unless dependent
          content
        end
      end
    end
  end

  module SearchFields
    def mapped(resource)
      DecidimCfjContentReferencesCachedViewer.without_viewer { super }
    end
  end
end

Rails.application.config.to_prepare do
  DecidimCfjContentReferencesScope.singleton_class.prepend(DecidimCfjContentReferencesCachedViewer::Visibility)
  Decidim::ViewModel.prepend(DecidimCfjContentReferencesCachedViewer::Cell)
  Decidim::SearchResourceFieldsMapper.prepend(DecidimCfjContentReferencesCachedViewer::SearchFields)
end
