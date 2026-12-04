# frozen_string_literal: true

require_relative "../decidim/cfj/blob_reference_relinker"

# 本文の組織では表示されない blob の参照を、その組織のエディター画像の複製に付け替える。
#
# 使い方:
#   rails decidim:cfj:relink_blob_references  # 対象と書いた人を表示するだけ
#   rails decidim:cfj:relink_blob_references APPLY=1 ONLY=Decidim::Blogs::Post#1,Decidim::Assembly#2
#     # 一覧を確かめ、管理者が書いた本文だけを挙げて付け替える
namespace :decidim do
  namespace :cfj do
    desc "Copy images referenced from content of another organization and relink them (APPLY=1 to write)"
    task relink_blob_references: :environment do
      only = ENV["ONLY"].split(",").map(&:strip).compact_blank if ENV["ONLY"].present?
      abort "Some images failed. See the lines starting with \"failed\"." unless Decidim::Cfj::BlobReferenceRelinker.new.run(apply: ENV["APPLY"] == "1", only:)
    end
  end
end
