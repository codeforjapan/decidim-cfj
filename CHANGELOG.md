# Change Log

## [1.25.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.25.1...v1.25.2) (2026-12-30)


### Bug Fixes

* 日本語の訳が無く英語で表示されていた文言に訳を足す ([#1097](https://github.com/codeforjapan/decidim-cfj/issues/1097)) ([1016f1d](https://github.com/codeforjapan/decidim-cfj/commit/1016f1d6e4d2c8a884b48188c9be81ed3ccae3f0))

## [1.25.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.25.0...v1.25.1) (2026-12-29)


### Bug Fixes

* show no image in content when the organization is not known ([#1094](https://github.com/codeforjapan/decidim-cfj/issues/1094)) ([6895de4](https://github.com/codeforjapan/decidim-cfj/commit/6895de4a63ff4a6c51fb2dbf068aeedb255b9fcc))

## [1.25.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.24.2...v1.25.0) (2026-12-28)


### Features

* * を外した後の CSP を Report-Only で出し、違反の報告をログに残す ([#1085](https://github.com/codeforjapan/decidim-cfj/issues/1085)) ([ec58178](https://github.com/codeforjapan/decidim-cfj/commit/ec58178a50cb266a20ebe80c7e52144a01349cfd))

## [1.24.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.24.1...v1.24.2) (2026-12-28)


### Bug Fixes

* keep what is shown to other users from depending on the viewer ([#1081](https://github.com/codeforjapan/decidim-cfj/issues/1081)) ([025d137](https://github.com/codeforjapan/decidim-cfj/commit/025d137057b45be663d7d60c306a3d2ab9a1e718))
* render a reference in content only for the users who can see the record ([#1080](https://github.com/codeforjapan/decidim-cfj/issues/1080)) ([af5cd61](https://github.com/codeforjapan/decidim-cfj/commit/af5cd6154a2c53c4194e2d9c39c28aef147daab9))
* show no attachment in content when its record is not published ([#1083](https://github.com/codeforjapan/decidim-cfj/issues/1083)) ([653feb4](https://github.com/codeforjapan/decidim-cfj/commit/653feb4d6046612bc6fdb4573ebdd122e7e9afff))

## [1.24.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.24.0...v1.24.1) (2026-12-24)


### Bug Fixes

* keep more of the references that are not rendered when content is edited ([#1077](https://github.com/codeforjapan/decidim-cfj/issues/1077)) ([3403060](https://github.com/codeforjapan/decidim-cfj/commit/34030607df6e939000d1c97141649693e0be508f))
* render no reference in content to a record that is not published ([#1076](https://github.com/codeforjapan/decidim-cfj/issues/1076)) ([3974635](https://github.com/codeforjapan/decidim-cfj/commit/3974635e9870762a9f117bc5bfddd892832397f4))

## [1.24.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.23.3...v1.24.0) (2026-12-23)


### Features

* decidim-templates を入れ、アンケート・提案の回答・ブロックの理由文のテンプレートを使えるようにする ([#1062](https://github.com/codeforjapan/decidim-cfj/issues/1062)) ([4fc700f](https://github.com/codeforjapan/decidim-cfj/commit/4fc700ff894fcc33fe90daaced1634676b5b34dc))


### Bug Fixes

* check the organization of the records referenced in content ([#1069](https://github.com/codeforjapan/decidim-cfj/issues/1069)) ([185cd25](https://github.com/codeforjapan/decidim-cfj/commit/185cd2512e2e4fc5853319b63e571d0367c32048))
* HTML ブロックで &lt;style&gt; と &lt;svg&gt; を表示できるようにする ([#1060](https://github.com/codeforjapan/decidim-cfj/issues/1060)) ([6193fd6](https://github.com/codeforjapan/decidim-cfj/commit/6193fd6fce02ea8b951d6265f9aca82a25797dce))
* keep the image variation when content rendered for the editor is saved ([#1059](https://github.com/codeforjapan/decidim-cfj/issues/1059)) ([5b13465](https://github.com/codeforjapan/decidim-cfj/commit/5b13465b6ba0319a40f39cb27290c57a45df5b4d))
* leave a GlobalID that names an unknown class as it is in content ([#1071](https://github.com/codeforjapan/decidim-cfj/issues/1071)) ([e0bdb6c](https://github.com/codeforjapan/decidim-cfj/commit/e0bdb6ce5a604e5594e369b906bf9ab410b0d80d))
* アンケート回答と非公開ミーティングの添付ファイルを非公開ダウンロードに変更 ([#1075](https://github.com/codeforjapan/decidim-cfj/issues/1075)) ([0f64d7d](https://github.com/codeforjapan/decidim-cfj/commit/0f64d7da637c55cd0e323a4a01c1b41896f5feda))
* 組織不明の場合は本文中の参照を表示しない ([#1073](https://github.com/codeforjapan/decidim-cfj/issues/1073)) ([8147c50](https://github.com/codeforjapan/decidim-cfj/commit/8147c50769e49b3ca891ba94c42aa28ecb9b1192))

## [1.23.3](https://github.com/codeforjapan/decidim-cfj/compare/v1.23.2...v1.23.3) (2026-12-17)


### Bug Fixes

* refuse participatory text .odt files with unsafe entries ([#1058](https://github.com/codeforjapan/decidim-cfj/issues/1058)) ([411b567](https://github.com/codeforjapan/decidim-cfj/commit/411b56724a6c2339039d4df3e47019707d614d5e))
* ツールチップと会議の埋め込みの XSS を本家の修正の写しで防ぐ ([#1051](https://github.com/codeforjapan/decidim-cfj/issues/1051)) ([e38f271](https://github.com/codeforjapan/decidim-cfj/commit/e38f271d39eed852f0af5903d7a23fa0981176be))
* 地図の区域の形の変更が保存されない問題を直した navigation_maps に上げる ([#1057](https://github.com/codeforjapan/decidim-cfj/issues/1057)) ([389b92b](https://github.com/codeforjapan/decidim-cfj/commit/389b92b7f0376907d21820a95188b49dce297875))

## [1.23.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.23.1...v1.23.2) (2026-12-14)


### Bug Fixes

* update Rails to 8.1.4.1 ([#1002](https://github.com/codeforjapan/decidim-cfj/issues/1002)) ([f2bcca6](https://github.com/codeforjapan/decidim-cfj/commit/f2bcca66a6e21426d81e61e2a7e3c776befc2648))
* 言語付きの URL への転送で、パスの記号をエスケープして 500 にならないようにする ([#1029](https://github.com/codeforjapan/decidim-cfj/issues/1029)) ([993c43d](https://github.com/codeforjapan/decidim-cfj/commit/993c43d5a24c4351525eaba8c8e441b8f2ac4c98))

## [1.23.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.23.0...v1.23.1) (2026-12-11)


### Bug Fixes

* 本文の画像の変換の指定を、本家の BlobVariation と同じ範囲に限る ([#1026](https://github.com/codeforjapan/decidim-cfj/issues/1026)) ([2d6f311](https://github.com/codeforjapan/decidim-cfj/commit/2d6f31131d00219fe84bfc8a0d7bee6654fe307e))

## [1.23.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.22.6...v1.23.0) (2026-12-10)


### Features

* add email to logging fliter ([#1020](https://github.com/codeforjapan/decidim-cfj/issues/1020)) ([5c0647b](https://github.com/codeforjapan/decidim-cfj/commit/5c0647b8df1c38c4a3f7e9e316f7adc425bb028d))


### Bug Fixes

* keep the bulk issue buttons disabled until the CSV download starts ([#1021](https://github.com/codeforjapan/decidim-cfj/issues/1021)) ([422793c](https://github.com/codeforjapan/decidim-cfj/commit/422793c05c1ab09bdb06ee14d55305e19f3f5178))
* 本文中のファイルの参照を、その組織のエディター画像と添付ファイルに限る ([#1013](https://github.com/codeforjapan/decidim-cfj/issues/1013)) ([f05515c](https://github.com/codeforjapan/decidim-cfj/commit/f05515cf11b226b06ee1bd470376763cda5a7c31))

## [1.22.6](https://github.com/codeforjapan/decidim-cfj/compare/v1.22.5...v1.22.6) (2026-12-07)


### Bug Fixes

* オープンデータのダウンロードで同名の添付のうち最新のものを返す ([#1008](https://github.com/codeforjapan/decidim-cfj/issues/1008)) ([5b5ae51](https://github.com/codeforjapan/decidim-cfj/commit/5b5ae51040d9e941e998545eef0ee20a40de13d7))
* 見つからない packs はキャッシュさせない 404 をその場で返す ([#1009](https://github.com/codeforjapan/decidim-cfj/issues/1009)) ([7f1b602](https://github.com/codeforjapan/decidim-cfj/commit/7f1b6024e47564028f5d0454e72d7cb9f905bda7))

## [1.22.5](https://github.com/codeforjapan/decidim-cfj/compare/v1.22.4...v1.22.5) (2026-12-03)


### Bug Fixes

* set SameSite=Lax on the session cookie ([#987](https://github.com/codeforjapan/decidim-cfj/issues/987)) ([491e06f](https://github.com/codeforjapan/decidim-cfj/commit/491e06fb995f432f42e59d006cbd9f6d0f46eaba))

## [1.22.4](https://github.com/codeforjapan/decidim-cfj/compare/v1.22.3...v1.22.4) (2026-12-01)


### Bug Fixes

* Awesome のメニューのブロック名を「グローバルメニュー」にする ([#999](https://github.com/codeforjapan/decidim-cfj/issues/999)) ([16c25b5](https://github.com/codeforjapan/decidim-cfj/commit/16c25b57e5cae1c4b7e90203b41dbe3f361b402e))
* Rack::Attack を利用者の IP で数え、ログインの制限をロケール付きのパスにも効かせる ([#1004](https://github.com/codeforjapan/decidim-cfj/issues/1004)) ([f49d2a6](https://github.com/codeforjapan/decidim-cfj/commit/f49d2a68d2e276aea05d500e9dd6153adb228442))
* ログイン系の画面にも Content-Security-Policy ヘッダーを付ける ([#991](https://github.com/codeforjapan/decidim-cfj/issues/991)) ([e57f790](https://github.com/codeforjapan/decidim-cfj/commit/e57f790c0e64ab0b9215d7ef9f474375925743cb))
* 最近のアクティビティのブロックが 500 になるのを直す ([#1001](https://github.com/codeforjapan/decidim-cfj/issues/1001)) ([34f2af2](https://github.com/codeforjapan/decidim-cfj/commit/34f2af28f0f56462ba133d394207db460d449ba3))
* 座標が NaN の提案・会議で API が 500 になるのを直す ([#1000](https://github.com/codeforjapan/decidim-cfj/issues/1000)) ([188afbf](https://github.com/codeforjapan/decidim-cfj/commit/188afbf6267782417f33b28b326360fc14371d4d))
* 静的ファイルにも X-Content-Type-Options: nosniff を付ける ([#993](https://github.com/codeforjapan/decidim-cfj/issues/993)) ([841f6d3](https://github.com/codeforjapan/decidim-cfj/commit/841f6d30f74febd5576783f94d1632c05e4a542e))

## [1.22.3](https://github.com/codeforjapan/decidim-cfj/compare/v1.22.2...v1.22.3) (2026-11-19)


### Bug Fixes

* look up comments, amendments and coauthors within the current organization ([#986](https://github.com/codeforjapan/decidim-cfj/issues/986)) ([4bbd756](https://github.com/codeforjapan/decidim-cfj/commit/4bbd756ea1ae6a49b9ca1eaca3b8d93bfb694298))
* 存在しないクラス名の記録があると管理ログが500になる問題を修正 ([#989](https://github.com/codeforjapan/decidim-cfj/issues/989)) ([a3a87b2](https://github.com/codeforjapan/decidim-cfj/commit/a3a87b26ce332e0b6532eeda3717add5f6a5b2f1))

## [1.22.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.22.1...v1.22.2) (2026-11-18)


### Bug Fixes

* avoid 500 errors on comments without an author and on meta images ([#981](https://github.com/codeforjapan/decidim-cfj/issues/981)) ([99301e2](https://github.com/codeforjapan/decidim-cfj/commit/99301e210ce43beee548f50f739a2dded2079560))
* render the error pages as HTML whatever format was requested ([#982](https://github.com/codeforjapan/decidim-cfj/issues/982)) ([149b65d](https://github.com/codeforjapan/decidim-cfj/commit/149b65d9ed3ea6ddd155e5c9b66e3a69c6917e88))

## [1.22.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.22.0...v1.22.1) (2026-11-15)


### Bug Fixes

* render the admin poll questions only for users who can update the poll ([#975](https://github.com/codeforjapan/decidim-cfj/issues/975)) ([99c4d3d](https://github.com/codeforjapan/decidim-cfj/commit/99c4d3dd737060c3509d4521fd3ecf7dde9f1666))

## [1.22.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.21.5...v1.22.0) (2026-11-11)


### Features

* expire confirmation links after one day ([#955](https://github.com/codeforjapan/decidim-cfj/issues/955)) ([6513162](https://github.com/codeforjapan/decidim-cfj/commit/65131621f7dc65ff90c69a3fbcf29b1914449144))


### Bug Fixes

* apply the meeting read permission to calendar files, versions and poll questions ([#969](https://github.com/codeforjapan/decidim-cfj/issues/969)) ([388fb51](https://github.com/codeforjapan/decidim-cfj/commit/388fb51ab0d1b25737fbdfc2ea4b2c5c2b7a62d5))
* fetch remote avatars and attachments through SsrfFilter ([#938](https://github.com/codeforjapan/decidim-cfj/issues/938)) ([15d6e92](https://github.com/codeforjapan/decidim-cfj/commit/15d6e92cb0f9d68100f88b6c85ff5aeabac68aa5))
* last comment visibility ([#939](https://github.com/codeforjapan/decidim-cfj/issues/939)) ([0f05404](https://github.com/codeforjapan/decidim-cfj/commit/0f05404caac5a1ce925b61bb12349d774a69439e))
* redirect to root on unparsable URLs in the link page ([#957](https://github.com/codeforjapan/decidim-cfj/issues/957)) ([1e09624](https://github.com/codeforjapan/decidim-cfj/commit/1e09624ec66d374efc597e25d7b6e7a71835c14d))
* resolve OAuth clients within the current organization ([#973](https://github.com/codeforjapan/decidim-cfj/issues/973)) ([d0cd8d5](https://github.com/codeforjapan/decidim-cfj/commit/d0cd8d53611af9603221b5c4f9f348769d14d087))
* アカウントIDの説明を全画面で通常の登録画面とそろえる ([#951](https://github.com/codeforjapan/decidim-cfj/issues/951)) ([fb26329](https://github.com/codeforjapan/decidim-cfj/commit/fb26329c3e1b241ae01ab9aa853765e259abd85f))

## [1.21.5](https://github.com/codeforjapan/decidim-cfj/compare/v1.21.4...v1.21.5) (2026-10-31)


### Bug Fixes

* look up export resource_id within the exported component ([#948](https://github.com/codeforjapan/decidim-cfj/issues/948)) ([81ff98c](https://github.com/codeforjapan/decidim-cfj/commit/81ff98c160df24b363c5c33e1e4a43e71bf35282))
* resolve decidim_awesome admin records within the current organization ([#947](https://github.com/codeforjapan/decidim-cfj/issues/947)) ([ca2cd02](https://github.com/codeforjapan/decidim-cfj/commit/ca2cd023753ea074d5858b5b0dfafb1865514004))
* resolve included_in and previous_space among visible records of the organization ([#949](https://github.com/codeforjapan/decidim-cfj/issues/949)) ([7a0f10b](https://github.com/codeforjapan/decidim-cfj/commit/7a0f10b5132b65df15d4d45f0e9cb020a56dbe2a))
* フォームの表示方法を修正 ([#942](https://github.com/codeforjapan/decidim-cfj/issues/942)) ([425e9d9](https://github.com/codeforjapan/decidim-cfj/commit/425e9d9d2f1a866ae5693a7be512ed0d4af422ff))

## [1.21.4](https://github.com/codeforjapan/decidim-cfj/compare/v1.21.3...v1.21.4) (2026-10-20)


### Bug Fixes

* DECIDIM_EXPIRE_SESSION_AFTER が本番で効いていない問題を修正する ([#923](https://github.com/codeforjapan/decidim-cfj/issues/923)) ([fb1d816](https://github.com/codeforjapan/decidim-cfj/commit/fb1d8165aa3de26343d6b4b06d7d483227574d90))
* keep tokens out of request, model, job and Sidekiq logs ([#936](https://github.com/codeforjapan/decidim-cfj/issues/936)) ([139af8d](https://github.com/codeforjapan/decidim-cfj/commit/139af8dae39724a948be9ab06df2e8f685f4438a))
* limit attachment title and weight edits to the edited record ([#934](https://github.com/codeforjapan/decidim-cfj/issues/934)) ([e19fca3](https://github.com/codeforjapan/decidim-cfj/commit/e19fca3d74c0ddd2748442f6f66d93ab5702fe26))
* prevent to_prepare from aborting or duplicating on development reload ([#916](https://github.com/codeforjapan/decidim-cfj/issues/916)) ([aca994f](https://github.com/codeforjapan/decidim-cfj/commit/aca994f2ea5e97722db26df8c120148b5112eb0c))
* refuse sign_in for users of another organization ([#927](https://github.com/codeforjapan/decidim-cfj/issues/927)) ([01a59a4](https://github.com/codeforjapan/decidim-cfj/commit/01a59a416df0dc89cb5c173c79a93b9aabd426ca))
* require STARTTLS and verify the certificate for SMTP in production ([#935](https://github.com/codeforjapan/decidim-cfj/issues/935)) ([da1ae11](https://github.com/codeforjapan/decidim-cfj/commit/da1ae11f1e9692ec79f4b6b30c14680294dc9a09))
* restrict Sidekiq::Web to system admins ([#933](https://github.com/codeforjapan/decidim-cfj/issues/933)) ([b980833](https://github.com/codeforjapan/decidim-cfj/commit/b9808335ebe4e5662e1e1ba13ef2fc037ba45bb4))
* scope user_extension postages to pending authorizations of the organization ([#937](https://github.com/codeforjapan/decidim-cfj/issues/937)) ([7fa7f69](https://github.com/codeforjapan/decidim-cfj/commit/7fa7f69a8b19378f054d5db8bec1853e5327f01f))
* スパム判定が sidekiq の並行実行で混線する問題を修正する ([#913](https://github.com/codeforjapan/decidim-cfj/issues/913)) ([f18dbad](https://github.com/codeforjapan/decidim-cfj/commit/f18dbad532653b5ccc780848c956e5406a82f0a2))
* 未導入の decidim-initiatives で学習タスクが途中停止する問題を修正する ([#914](https://github.com/codeforjapan/decidim-cfj/issues/914)) ([c36b8c9](https://github.com/codeforjapan/decidim-cfj/commit/c36b8c9dd659cab46a97ed4c87b7f888fbe55251))


### Performance Improvements

* exclude node_modules from Shakapacker staleness check ([#917](https://github.com/codeforjapan/decidim-cfj/issues/917)) ([2d7520b](https://github.com/codeforjapan/decidim-cfj/commit/2d7520b6d4c992c85293b978615eb24c8ed50c81))

## [1.21.3](https://github.com/codeforjapan/decidim-cfj/compare/v1.21.2...v1.21.3) (2026-10-06)


### Bug Fixes

* backport admin table column sorting (decidim/decidim[#16978](https://github.com/codeforjapan/decidim-cfj/issues/16978)) ([380b6c1](https://github.com/codeforjapan/decidim-cfj/commit/380b6c1e13046e4efae1c3861afcc85c429f973c))
* backport admin table column sorting (decidim/decidim[#16978](https://github.com/codeforjapan/decidim-cfj/issues/16978)) ([74671ec](https://github.com/codeforjapan/decidim-cfj/commit/74671ec49701763d03a3fa35e8af4531ad98abc2))
* backport context-aware content renderers (decidim/decidim[#16545](https://github.com/codeforjapan/decidim-cfj/issues/16545)) ([#909](https://github.com/codeforjapan/decidim-cfj/issues/909)) ([e33f271](https://github.com/codeforjapan/decidim-cfj/commit/e33f2714424865203b4dbf516bf500ac2f6479be))
* match questionnaire answers by respondent, not by ip_hash ([35cf326](https://github.com/codeforjapan/decidim-cfj/commit/35cf326557212b06824513ae1835e980ad7ba322))
* match questionnaire answers by respondent, not by ip_hash ([adba3eb](https://github.com/codeforjapan/decidim-cfj/commit/adba3eb949bbc5517aa0311d600e69656ae998f6))
* raise ArgumentError when user and session_token are not present ([c42f345](https://github.com/codeforjapan/decidim-cfj/commit/c42f34583b059e6a95a3caab22dfffb61bae994d))
* エディタでリンクが消える問題に対処する ([e33f271](https://github.com/codeforjapan/decidim-cfj/commit/e33f2714424865203b4dbf516bf500ac2f6479be))
* ゴミ箱に入れたコンポーネントのコメントで参加空間のトップページが 500 になる問題を修正 ([#911](https://github.com/codeforjapan/decidim-cfj/issues/911)) ([96fb16c](https://github.com/codeforjapan/decidim-cfj/commit/96fb16c2b74bca1764fe85bc419e68a5f3de23e3))
* 本文のリンクが gid のまま sanitize されて href を失う問題を修正 ([#912](https://github.com/codeforjapan/decidim-cfj/issues/912)) ([ca02655](https://github.com/codeforjapan/decidim-cfj/commit/ca0265524dae1cbfec7240c852f279945df03163))

## [1.21.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.21.1...v1.21.2) (2026-09-19)


### Bug Fixes

* extract Decidim::Admin::BulkUserImportForm ([08f79d6](https://github.com/codeforjapan/decidim-cfj/commit/08f79d62da7a553ceae155d119f6ead7a48ef41c))
* import initializeCommentsDropdown from decidim-comment gem ([8afd9b8](https://github.com/codeforjapan/decidim-cfj/commit/8afd9b859c107f6dc2aa83b2697324970b6a738a))
* keep the assembly sidebar on the bulk account issue page ([a546a48](https://github.com/codeforjapan/decidim-cfj/commit/a546a48169f71651232cc0deb47e08e509e72f7e))
* keep the assembly sidebar on the bulk account issue page ([f73eeff](https://github.com/codeforjapan/decidim-cfj/commit/f73eeff7c4d32c0d3f4b365a749ffc3d53cc921a))
* keep the sidebar on the bulk user import page ([2149709](https://github.com/codeforjapan/decidim-cfj/commit/214970926b5b3a3989e4a73947a56a84fa5a9dec))
* keep the sidebar on the bulk user import page ([b503062](https://github.com/codeforjapan/decidim-cfj/commit/b50306243081c670aae162979bd8a2525cc58421))
* serialize bulk account issuing per organization ([27c40ab](https://github.com/codeforjapan/decidim-cfj/commit/27c40ab5b69ac9b42fa4aaf98a94eab2088cf647))

## [1.21.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.21.0...v1.21.1) (2026-09-10)


### Bug Fixes

* remove duplicated labels on the /system bulk issuing settings form ([5c056f5](https://github.com/codeforjapan/decidim-cfj/commit/5c056f590cb26cf5cc5578ab11e0646a5647122c))

## [1.21.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.20.1...v1.21.0) (2026-09-02)


### Features

* add /system settings UI and per-assembly bulk account issuing UI ([8ecbbf9](https://github.com/codeforjapan/decidim-cfj/commit/8ecbbf9bcd373bc896ec413f4924ec2a724a2273))
* add bulk_users:issue and bulk_users:configure tasks ([90fa242](https://github.com/codeforjapan/decidim-cfj/commit/90fa242911efc99778b10f32d0a44f13fcbccffa))
* add per-organization settings for bulk account issuing ([65ff3fd](https://github.com/codeforjapan/decidim-cfj/commit/65ff3fd25c489909a1a8e045ef7b441e576019e1))
* add per-space anonymous account issuer ([36c694f](https://github.com/codeforjapan/decidim-cfj/commit/36c694f88e36c7766fbd6787f849cf74fa520406))
* narrow the issued password charset to 29 readable characters ([7e9e557](https://github.com/codeforjapan/decidim-cfj/commit/7e9e557ddd1e634a513a00733a73daadc80bc82d))


### Bug Fixes

* build the importer only for real runs in the issuer ([a29574b](https://github.com/codeforjapan/decidim-cfj/commit/a29574b9aa502d819959a8ce1c55797060bf878b))
* CSV 一括登録の行数上限を CloudFront のタイムアウトに収まる値にする ([aa2c59b](https://github.com/codeforjapan/decidim-cfj/commit/aa2c59bd2d9d32759831499c349ed44340f43dd2))
* **forms:** backport survey in admin panel ([b1399ff](https://github.com/codeforjapan/decidim-cfj/commit/b1399ff240634b331727f68696f346b6d6dab33b))
* PDF 出力に CJK フォントを導入し、日本語で落ちないようにする ([09734cd](https://github.com/codeforjapan/decidim-cfj/commit/09734cde582ba5e674d5441e4f7ec6bd83c71eb5))
* **proposals:** backport proposal in admin panel ([006b966](https://github.com/codeforjapan/decidim-cfj/commit/006b9667232da0ad311736ffe1d2fc13db24f3ff))
* rake の一括登録で入力の取り違えを検知し、出力に BOM を付ける ([50cad07](https://github.com/codeforjapan/decidim-cfj/commit/50cad07067a7849d711f59c509c078bc320d73aa))
* require a dotted email domain so issued accounts can sign in ([fdd2cdf](https://github.com/codeforjapan/decidim-cfj/commit/fdd2cdf955be31e7d1cd8532c827209f8d4ba242))
* show the bulk issue menu only for enabled organizations ([f9ed414](https://github.com/codeforjapan/decidim-cfj/commit/f9ed414773f3c6dbcd1230b5dcf2f3c75c7dc673))
* **system:** backport password confirmation in system admin ([026036b](https://github.com/codeforjapan/decidim-cfj/commit/026036be6a6f6d930a112252735034c3a18dbd6f))

## [1.20.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.20.0...v1.20.1) (2026-08-28)


### Bug Fixes

* **meetings:** 管理画面のミーティング複製が必ず 500 になる問題を修正 ([dea1898](https://github.com/codeforjapan/decidim-cfj/commit/dea1898880d1d48ba6a0e5762719b5b9a3603285))
* **meetings:** 複製オーバーライドの消し忘れを起動時に検知する ([9c30420](https://github.com/codeforjapan/decidim-cfj/commit/9c30420f62878504c535bbedab57814862d375e3))
* reported_url の生成を rescue して壊れた参照全般に対応 ([caab391](https://github.com/codeforjapan/decidim-cfj/commit/caab39190efe33fdd0b133f929e699873221afe8))
* rescue の絞り込みで生まれた穴を塞ぎ、ログの誤診を防ぐ ([c4368f6](https://github.com/codeforjapan/decidim-cfj/commit/c4368f6aeca6bfafc9d816b04b4cdf690ca11ba6))
* rescue 範囲を実際の壊れ方に絞り、ドリフト検知を実効化する ([4ade331](https://github.com/codeforjapan/decidim-cfj/commit/4ade3318daa35220a644e850bce66f950c333fb1))
* オープンデータのエクスポートが nil の reportable で落ちる問題に対処 ([e6085dc](https://github.com/codeforjapan/decidim-cfj/commit/e6085dc1b1ce779b1d50dd7a1e39382df1aaf83c))
* コメントの過剰主張を正し、ログレベルを分離する ([ac7ce23](https://github.com/codeforjapan/decidim-cfj/commit/ac7ce2306602c853060dd79f23133b3bc3c34ed2))
* 一時障害の再送出をやめ、rescue を StandardError に一本化する ([04ecdd0](https://github.com/codeforjapan/decidim-cfj/commit/04ecdd0eeed82de59e02a19e22f4b6f7b44d7b71))
* 再送出対象を実際の一時障害に限定し、発火しないガードを修正する ([1ef1dc6](https://github.com/codeforjapan/decidim-cfj/commit/1ef1dc61664593bf393a3e747618d8047a46b1d7))

## [1.20.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.19.1...v1.20.0) (2026-08-27)


### Features

* **survey:** add weight column(table) for surver to reorder items ([0a3a33a](https://github.com/codeforjapan/decidim-cfj/commit/0a3a33a93413d8922e3252a96e6e29165f541e9f))


### Bug Fixes

* PumaWorkerKiller の閾値を CDK のタスク定義から ENV で受け取る ([ebb0668](https://github.com/codeforjapan/decidim-cfj/commit/ebb06689ff504876db657bc372940e3f7c45f71f))
* オープンデータのエクスポートが nil の blocking で落ちる問題に対処 ([4403fc1](https://github.com/codeforjapan/decidim-cfj/commit/4403fc1168c8d9c4d06fbad49d8b137339481eb9))

## [1.19.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.19.0...v1.19.1) (2026-08-13)


### Bug Fixes

* apply the same scope to the attachment weight assignment ([75869d6](https://github.com/codeforjapan/decidim-cfj/commit/75869d6f2e3302b30bfc6a784a3f2d6a62f5752b))
* check both sides of a verification conflict against the organization ([b592fa8](https://github.com/codeforjapan/decidim-cfj/commit/b592fa8063b41c58e08358e5f39b4a075e63ae23))
* compare the attachment against the record or organization in scope ([68908f2](https://github.com/codeforjapan/decidim-cfj/commit/68908f2db44d4962935ba44318b5b7e59a9afa90))
* hardening MultipleAttachments ([ed2a257](https://github.com/codeforjapan/decidim-cfj/commit/ed2a257442b28dbbd7136a9be99694e6360fde2d))
* scope admin conflicts to the current organization ([7f0b1ea](https://github.com/codeforjapan/decidim-cfj/commit/7f0b1ea9fd8ae5ff04aa361646bd2dd633322e76))
* scope publish answers to the authorised survey ([281770d](https://github.com/codeforjapan/decidim-cfj/commit/281770d53e71d9373e39c0c8d6a2cf20003e7995))
* scope verification conflict lookup to the user's organization ([05aba3a](https://github.com/codeforjapan/decidim-cfj/commit/05aba3af4d339de247e5b053548742fa766e4d10))

## [1.19.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.18.6...v1.19.0) (2026-07-30)


### Features

* add profilers in development ([3f7bb87](https://github.com/codeforjapan/decidim-cfj/commit/3f7bb87a289b4173b55e28bf852086bd0e1c5f47))


### Bug Fixes

* **initializers:** remove unused parameters ([ffddc5f](https://github.com/codeforjapan/decidim-cfj/commit/ffddc5f2505d1d6db819128ea3efd2b5bbab6070))
* remove Decidim::ContentParsers::BlobParserUpstreamFix ([53a55e9](https://github.com/codeforjapan/decidim-cfj/commit/53a55e914d8a5b6f37194403f8cf0fa633acc585))
* remove invalid packages ([bf6f5dc](https://github.com/codeforjapan/decidim-cfj/commit/bf6f5dc088f4b2115d22e2c2ecef18dc419e3fdd))
* update content_security_policies_extra in initializers ([0213fad](https://github.com/codeforjapan/decidim-cfj/commit/0213fad758654599b54372942ebde5bf79c94a45))

## [1.18.6](https://github.com/codeforjapan/decidim-cfj/compare/v1.18.5...v1.18.6) (2026-07-01)


### Bug Fixes

* delete:destroy_all タスクの修正と拡張 ([85da592](https://github.com/codeforjapan/decidim-cfj/commit/85da59231c969a2298130f67b72daf3d73d2f419))
* RuboCop違反を修正 ([03b9418](https://github.com/codeforjapan/decidim-cfj/commit/03b9418df4619e7dbce075d6b24cf2166d3b8144))

## [1.18.5](https://github.com/codeforjapan/decidim-cfj/compare/v1.18.4...v1.18.5) (2026-05-28)


### Bug Fixes

* CloseMeetingReminderGenerator の space_admins メモ化バグを修正 ([3455fd0](https://github.com/codeforjapan/decidim-cfj/commit/3455fd01e9997841aca7c8280301709e59d084bd))
* space_admins のメモ化をコンポーネント単位のハッシュに変更 ([b0d280f](https://github.com/codeforjapan/decidim-cfj/commit/b0d280ff1e4c1d398b003f0cb07bc508eb11a177))
* テストをクロス組織の順序依存なしに改善 ([f7e3cdd](https://github.com/codeforjapan/decidim-cfj/commit/f7e3cdd8b2177655afa9cd1f6d39eef6d52de8ec))

## [1.18.4](https://github.com/codeforjapan/decidim-cfj/compare/v1.18.3...v1.18.4) (2026-05-26)


### Bug Fixes

* DecidimAwesome::Config#sub_configs_for のN+1クエリを解消 ([293ba1e](https://github.com/codeforjapan/decidim-cfj/commit/293ba1ee7c6e82542ddd4e0d57fe09048c162b24))
* redefine invalid BLOB_REGEX and replace_blobs in decidim-core ([96894ed](https://github.com/codeforjapan/decidim-cfj/commit/96894ed87da76033a249e81c656762ee14e88d0b))

## [1.18.3](https://github.com/codeforjapan/decidim-cfj/compare/v1.18.2...v1.18.3) (2026-05-15)


### Bug Fixes

* do not use html_safe for text and icon ([ff10e06](https://github.com/codeforjapan/decidim-cfj/commit/ff10e0694284e8f2e14f745802c96c4eaeb2c5f7))
* enforce permission to newsletter ([d0de4bd](https://github.com/codeforjapan/decidim-cfj/commit/d0de4bdfbe0c7fd46bf53ad9c8b7d80488c7d179))
* orerride organization_name() to html_escape ([5af8877](https://github.com/codeforjapan/decidim-cfj/commit/5af8877eb10d4f4e4c465788ef90b24644cd5b3d))
* use AvatarFetcher for secure access ([5e2acf8](https://github.com/codeforjapan/decidim-cfj/commit/5e2acf8cda4d7965a9d44f2869005e85a92351dd))
* use AvatarFetcher in ApplicationUploader#remote_url= ([cb32d4a](https://github.com/codeforjapan/decidim-cfj/commit/cb32d4a6f012dbbaa064d389096ca07bf835f60b))
* 削除済みユーザーによる extra_data ブロックの 500 エラーを修正 ([5bc43b1](https://github.com/codeforjapan/decidim-cfj/commit/5bc43b1e830c8a969a947c683b4f491497cc63af))

## [1.18.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.18.1...v1.18.2) (2026-04-18)


### Bug Fixes

* harden BlobRenderer variation Hash ([40138a4](https://github.com/codeforjapan/decidim-cfj/commit/40138a4720d08df9da262dc43f9491e6b911cb22))
* increase PumaWorkerKiller RAM limit to 3072 MB ([39e73de](https://github.com/codeforjapan/decidim-cfj/commit/39e73de666f6b67cb87a2edf5ece79279faf7404))

## [1.18.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.18.0...v1.18.1) (2026-03-08)


### Bug Fixes

* update decidim-broadlistening-view to v0.1.2 ([67c3728](https://github.com/codeforjapan/decidim-cfj/commit/67c37281dd4e13068240bcd474011262be67dfc8))

## [1.18.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.17.0...v1.18.0) (2026-03-03)


### Features

* **GA:** disable EOLRuby checks ([1149075](https://github.com/codeforjapan/decidim-cfj/commit/11490750fa162e51806aa83e2a72e3415d1a7f4b))


### Bug Fixes

* show recent activities on unpublished/private space landing pages ([3f568ec](https://github.com/codeforjapan/decidim-cfj/commit/3f568ecb2e8812981c8cddc97778fc9a5ef97023))
* show recent comments on unpublished/private space landing pages ([fda5eb9](https://github.com/codeforjapan/decidim-cfj/commit/fda5eb93bbbb0110c56d79c9c807f4fdb807cf85))
* update PostgreSQL image to version 16 in docker-compose ([a2ecca5](https://github.com/codeforjapan/decidim-cfj/commit/a2ecca50fc704cc8e7f629ddc8300eaa942421ba))
* update PostgreSQL image to version 16 in GitHub Actions workflow ([7849d55](https://github.com/codeforjapan/decidim-cfj/commit/7849d557530b37079e762f4ea1dec196ad8512d6))

## [1.17.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.16.1...v1.17.0) (2026-02-17)


### Features

* last comments by participatory space scope in LastCommentCell ([7442b2e](https://github.com/codeforjapan/decidim-cfj/commit/7442b2efced6cf36de7930c3dc1d18e6fe923923))
* register last_comment content block for participatory process and assembly homepages ([4b4e185](https://github.com/codeforjapan/decidim-cfj/commit/4b4e1853d1f870573903d775ef8c6b7da8f41ec6))


### Bug Fixes

* handle nil author in Decidim::Comments::CommentSerializer to prevent NoMethodError ([fc835f5](https://github.com/codeforjapan/decidim-cfj/commit/fc835f5c0251b486de7ede61c2d54d21f53e4ae7))

## [1.16.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.16.0...v1.16.1) (2026-02-11)


### Bug Fixes

* add missing sidekiq queues for Decidim background jobs ([61bf27f](https://github.com/codeforjapan/decidim-cfj/commit/61bf27f31f03d74d1bc0e176aea82bceb9613c12))
* adjust Sidekiq queue priorities and concurrency settings ([e59ebcc](https://github.com/codeforjapan/decidim-cfj/commit/e59ebcc5a160b0efe9acbc2acdd784e015b15c4a))

## [1.16.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.15.1...v1.16.0) (2025-12-24)


### Features

* add decidim-broadlistening-view ([e8f14e1](https://github.com/codeforjapan/decidim-cfj/commit/e8f14e1c04ba899f9bd2c89b1012a56e56068e9d))


### Bug Fixes

* support I18N and translated fields ([ae8e124](https://github.com/codeforjapan/decidim-cfj/commit/ae8e124f42795ad4d3bac79b1bf081cfe3aa68f4))

## [1.15.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.15.0...v1.15.1) (2025-12-15)


### Bug Fixes

* add mobile menu support to menu hacks feature ([4b1b431](https://github.com/codeforjapan/decidim-cfj/commit/4b1b43182aa1d89f42fbb1538f120752fc113afb))

## [1.15.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.14.0...v1.15.0) (2025-11-19)


### Features

* add brakeman ([4357928](https://github.com/codeforjapan/decidim-cfj/commit/43579280dfec8b92977c7b6bd1c9cd3ecea84ec0))
* add GitHub Actions to scan with brakeman ([e38c158](https://github.com/codeforjapan/decidim-cfj/commit/e38c158e95a3166d21fd9be79bb42a0647ad104b))


### Bug Fixes

* update actions/upload-artifact@v4 ([633620b](https://github.com/codeforjapan/decidim-cfj/commit/633620be680f0eea78aaa518cd903d6528df6521))

## [1.14.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.13.2...v1.14.0) (2025-09-18)


### Features

* add newsletter mailer spec ([84c3c4c](https://github.com/codeforjapan/decidim-cfj/commit/84c3c4cd6b25b9da63cc286fbe58e5acff16375e))
* add spec of logo attached ([c29a78a](https://github.com/codeforjapan/decidim-cfj/commit/c29a78adf08c5cc26c326f3b5adfadac9376c204))


### Bug Fixes

* bundle update rexml ([c87b766](https://github.com/codeforjapan/decidim-cfj/commit/c87b7665e7988cabcaa75e4d482a2415b8b1f36d))
* remove omniauth-line_login/Gemfile.lock ([61149d6](https://github.com/codeforjapan/decidim-cfj/commit/61149d6e8e02a89a1a42beb438fdc08f0d1c19e0))
* update graphql, rack, and nokogiri ([f12d1e3](https://github.com/codeforjapan/decidim-cfj/commit/f12d1e386ceef1efe9c6a2f6db6a3bab34a906d4))

## [1.13.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.13.1...v1.13.2) (2025-09-17)


### Bug Fixes

* add nickname validations to Decidim::OmniauthRegistrationForm ([d454037](https://github.com/codeforjapan/decidim-cfj/commit/d454037080a78d61b4a189b8898de1d9567b6e89))

## [1.13.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.13.0...v1.13.1) (2025-09-12)


### Bug Fixes

* add Cloudfront logo helper to ApplicationMailer ([cfbe3e3](https://github.com/codeforjapan/decidim-cfj/commit/cfbe3e323734060d58ed2b7ef58962897863f9c4))
* update Cloudfront logo helper to use Cell classes instead of Mailer ([0d8d38e](https://github.com/codeforjapan/decidim-cfj/commit/0d8d38e5d55b103c7a4999d36cca409912a1bfda))

## [1.13.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.12.0...v1.13.0) (2025-09-12)


### Features

* add CloudFront integration for logo assets in layouts and mailer templates ([9ed0b07](https://github.com/codeforjapan/decidim-cfj/commit/9ed0b07ceb09e9c16625f1a63c96e37d9c262b0f))
* include CloudFrontLogoHelper in Cell::ViewModel for logo support ([cd16983](https://github.com/codeforjapan/decidim-cfj/commit/cd169837ca68a956e5d98f0f5ed29add46e3cd9d))
* restore mail with logo test ([c712c55](https://github.com/codeforjapan/decidim-cfj/commit/c712c55dc9fe9d4c96a4aa874ce1682e7c7942b8))


### Bug Fixes

* error ([f89e625](https://github.com/codeforjapan/decidim-cfj/commit/f89e6251ffab38c8e2fd939829a6c789de45d0d1))
* lint ([f06ec00](https://github.com/codeforjapan/decidim-cfj/commit/f06ec000b237d7db46bf837a71adaa2304bec7aa))
* lint ([242f5ae](https://github.com/codeforjapan/decidim-cfj/commit/242f5ae85550f95c692c15fd9f8917bdddb300c6))
* lint ([65f88c1](https://github.com/codeforjapan/decidim-cfj/commit/65f88c13e19e00c5ae832754450d50faf131d8d0))
* lint ([f3a6f99](https://github.com/codeforjapan/decidim-cfj/commit/f3a6f993d8bc406ecba30b0248a212159b2948bb))
* remove debug log ([cf7e3e1](https://github.com/codeforjapan/decidim-cfj/commit/cf7e3e15761f8823354e4fad0e5b6bfb1698a2ab))
* rollback files ([33e0051](https://github.com/codeforjapan/decidim-cfj/commit/33e0051ee28db9892f6d5a3acf6bd2cae61a59dc))
* spec error ([0734d1a](https://github.com/codeforjapan/decidim-cfj/commit/0734d1a456cea541e9594b8ef1c8b6b89b7450e7))
* spec error ([8e4eadf](https://github.com/codeforjapan/decidim-cfj/commit/8e4eadfd925892189777dcdf849b8663748019f7))
* spec error ([9ea456a](https://github.com/codeforjapan/decidim-cfj/commit/9ea456ad35d5e22c1f937d0e78ef5f13b6e87ca2))
* update logo helper to use organization host instead of cdn_host ([d15ec3d](https://github.com/codeforjapan/decidim-cfj/commit/d15ec3d61e449c078b66db8935e1ab88e182fb48))
* use Decidim::CloudfrontLogoHelper in Decidim::ApplicationMailer ([7325c75](https://github.com/codeforjapan/decidim-cfj/commit/7325c758ad750a84050c51f6ac7b80a3dae82662))

## [1.12.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.11.5...v1.12.0) (2025-09-04)


### Features

* add Decidim::Search in UPGRADE.md ([6887188](https://github.com/codeforjapan/decidim-cfj/commit/6887188e9324e46520ca546ddfa65d3e6682c7aa))
* update CfjOsm in UPGRADE.md ([0ec5fcd](https://github.com/codeforjapan/decidim-cfj/commit/0ec5fcdb0af56024c8e1f160e300f06f5b522d8b))
* update uploaders in UPGRADE.md ([163c10e](https://github.com/codeforjapan/decidim-cfj/commit/163c10ececed5f3b21b1f9255d38089379b47bc1))


### Bug Fixes

* force to use locale in JA ([31e7432](https://github.com/codeforjapan/decidim-cfj/commit/31e7432d8c7235aac320590b2e9db0d04347c4d5))
* lint ([97c59f0](https://github.com/codeforjapan/decidim-cfj/commit/97c59f032bff709dfd3b04a05cf05639e3d4449f))
* nickname validation error ([92a5cee](https://github.com/codeforjapan/decidim-cfj/commit/92a5cee3c175ede11bb32b799a66dfe7f620b9f5))
* simplify and update nickname validation specs ([94f20b4](https://github.com/codeforjapan/decidim-cfj/commit/94f20b49e5010c62db6ea1776934712b93b81c0f))
* update system spec ([8c1c59d](https://github.com/codeforjapan/decidim-cfj/commit/8c1c59dd769cbfed3ce30d3d7202324e6ff23d7b))

## [1.11.5](https://github.com/codeforjapan/decidim-cfj/compare/v1.11.4...v1.11.5) (2025-08-28)


### Bug Fixes

* sub hero headline message in footer ([2876bb7](https://github.com/codeforjapan/decidim-cfj/commit/2876bb74543ac8de96584051043fa9f7873394fe))

## [1.11.4](https://github.com/codeforjapan/decidim-cfj/compare/v1.11.3...v1.11.4) (2025-08-05)


### Bug Fixes

* attached images should not be external-link ([c4dc752](https://github.com/codeforjapan/decidim-cfj/commit/c4dc752ecbb57b153f33af60503bc737bee45b40))

## [1.11.3](https://github.com/codeforjapan/decidim-cfj/compare/v1.11.2...v1.11.3) (2025-08-02)


### Bug Fixes

* 管理画面でnicknameが空のユーザーのエラーを修正 ([c4faf5f](https://github.com/codeforjapan/decidim-cfj/commit/c4faf5ff09bc9ba181239f5ebc74d73c25eccda9))

## [1.11.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.11.1...v1.11.2) (2025-07-31)


### Bug Fixes

* support `share_button_disabled` in collaborative_draft ([f860d37](https://github.com/codeforjapan/decidim-cfj/commit/f860d37dda9713279ba25b85fe6e55fcca9ab37a))

## [1.11.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.11.0...v1.11.1) (2025-07-31)


### Bug Fixes

* correct user and authorization handling in user_extension commands and views ([b3e8925](https://github.com/codeforjapan/decidim-cfj/commit/b3e8925c989742879b85e1b7fc8a0c937cb86759))
* invitation edit view template terms-of-service ([54a8ee0](https://github.com/codeforjapan/decidim-cfj/commit/54a8ee0d2dc30fc1e35d9fe19df713974cee42eb))
* lint ([dbf6e19](https://github.com/codeforjapan/decidim-cfj/commit/dbf6e1954f51a6919f6894c53c761a3da1e21a4a))
* simplify CreateOmniauthCommandsOverrides#create_new_user and UpdateCommandsOverrides#update_user_extension ([15e5081](https://github.com/codeforjapan/decidim-cfj/commit/15e5081da4dcbbcf31d56b15b2e44de4baeb5656))

## [1.11.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.10.2...v1.11.0) (2025-07-29)


### Features

* support mobile logo ([af2bd81](https://github.com/codeforjapan/decidim-cfj/commit/af2bd81f8b08a2e1ac55a2fd3a2eaaab0b224288))


### Bug Fixes

* add navigation_maps.ja.yml ([b5ad589](https://github.com/codeforjapan/decidim-cfj/commit/b5ad5899eae73e821c022fcb1618d901d8199da5))
* content_type and extension ([2c79525](https://github.com/codeforjapan/decidim-cfj/commit/2c795258d860dd553533cb6f22e441e80bc94d31))

## [1.10.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.10.1...v1.10.2) (2025-07-22)


### Bug Fixes

* add footer_topics in footer ([b17e50f](https://github.com/codeforjapan/decidim-cfj/commit/b17e50fbddb706f80462d4723ed34615b84ffb5c))
* old locales data ([8f0348a](https://github.com/codeforjapan/decidim-cfj/commit/8f0348a53e047259ee33c06efc60c79e6f2db595))
* remove aria attribute as v0.29.2 ([ee839bd](https://github.com/codeforjapan/decidim-cfj/commit/ee839bd0039458c56dfb0f5e175f6124028b5dd8))

## [1.10.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.10.0...v1.10.1) (2025-07-18)


### Bug Fixes

* add locales in EN ([2c828bd](https://github.com/codeforjapan/decidim-cfj/commit/2c828bd6206fd6721e72443ffb44a1be189f1564))

## [1.10.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.9.0...v1.10.0) (2025-07-18)


### Features

* add settings for components ([730e19c](https://github.com/codeforjapan/decidim-cfj/commit/730e19ce1225f7ba6549ea3f4844c7526d1da8fd))
* hide parts if settings is disabled ([b36a93d](https://github.com/codeforjapan/decidim-cfj/commit/b36a93d411d156f90938cf2ac20fccdc03259d06))


### Bug Fixes

* add locale data ([ece5d10](https://github.com/codeforjapan/decidim-cfj/commit/ece5d10c457a657a3f293ff5719cad41d3f25dc2))
* rubocop ([1a9e6bd](https://github.com/codeforjapan/decidim-cfj/commit/1a9e6bdcb9fd2f9dd1f27d2cfab07ca0049bac8e))

## [1.9.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.8.1...v1.9.0) (2025-07-13)


### Features

* update github workflow ([f990e45](https://github.com/codeforjapan/decidim-cfj/commit/f990e45ea4e6f16582de3fdd26c6676d101e148f))


### Bug Fixes

* disable message functionality in profile actions via patch ([8b4dc8f](https://github.com/codeforjapan/decidim-cfj/commit/8b4dc8fb241b5285e781f7f4a76c2b711d06aa3d))
* ProposalState model with token generation bug fix ([c90528b](https://github.com/codeforjapan/decidim-cfj/commit/c90528ba954556623553b320743c2dc531ce2534))
* spec ([86136d4](https://github.com/codeforjapan/decidim-cfj/commit/86136d448180968223974b73ba1694df31d4bb28))

## [1.8.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.8.0...v1.8.1) (2025-07-09)


### Bug Fixes

* content_type not found error ([d673b3b](https://github.com/codeforjapan/decidim-cfj/commit/d673b3b7d757e3e7de67fca2ea8d7283c58a9818))

## [1.8.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.7.8...v1.8.0) (2025-05-28)


### Features

* change imagemagick binary ([faae0a4](https://github.com/codeforjapan/decidim-cfj/commit/faae0a4e494f5950c006804d51a590c12d8e989a))


### Bug Fixes

* GA: remove unused envvar ([cf2f484](https://github.com/codeforjapan/decidim-cfj/commit/cf2f484d15eaab658dafb8a9090dcf3e749059c4))
* remove unused packages ([356366a](https://github.com/codeforjapan/decidim-cfj/commit/356366a5c100071579c1132846387b578a25f15f))

## [1.7.8](https://github.com/codeforjapan/decidim-cfj/compare/v1.7.7...v1.7.8) (2025-05-12)


### Bug Fixes

* update decidim-module-decidim_awesome ([0f66711](https://github.com/codeforjapan/decidim-cfj/commit/0f667116cfc53be1692f1746d567c563f82079e2))

## [1.7.7](https://github.com/codeforjapan/decidim-cfj/compare/v1.7.6...v1.7.7) (2025-05-02)


### Bug Fixes

* mail logo bug ([676e0b4](https://github.com/codeforjapan/decidim-cfj/commit/676e0b46b429a8dbb20d56d0fc172879f9df64db))
* remove decidim.scss and settings.scss ([141b166](https://github.com/codeforjapan/decidim-cfj/commit/141b166b52f1b48c9bab3591dd58c9b4ad1704d6))

## [1.7.6](https://github.com/codeforjapan/decidim-cfj/compare/v1.7.5...v1.7.6) (2025-04-22)


### Bug Fixes

* default_locale should be `ja` ([6a8c8a8](https://github.com/codeforjapan/decidim-cfj/commit/6a8c8a8dd6530babc372ba8806f5bc29de7e3d4a))

## [1.7.5](https://github.com/codeforjapan/decidim-cfj/compare/v1.7.4...v1.7.5) (2025-04-15)


### Bug Fixes

* change expire ([12f49aa](https://github.com/codeforjapan/decidim-cfj/commit/12f49aa790644db65fbef18a549bb3f0e908be9b))
* lint ([dd28f3e](https://github.com/codeforjapan/decidim-cfj/commit/dd28f3eeff410841c2ed0eb7c87ccd0051ed5331))
* mail logo url ([05a2e6a](https://github.com/codeforjapan/decidim-cfj/commit/05a2e6ad58031fa8c746127a96d5af75863c5b5c))
* mail template ([6b26ee7](https://github.com/codeforjapan/decidim-cfj/commit/6b26ee75064574003c5096537331cab2dc6046f7))
* urls_expire_in to nil ([78b625e](https://github.com/codeforjapan/decidim-cfj/commit/78b625e7b56321300902273ebe1a8e3d10147afa))

## [1.7.4](https://github.com/codeforjapan/decidim-cfj/compare/v1.7.3...v1.7.4) (2025-03-31)


### Bug Fixes

* disable external link ([3bd6b46](https://github.com/codeforjapan/decidim-cfj/commit/3bd6b46467f40097195262f54d92a02489695ccf))

## [1.7.3](https://github.com/codeforjapan/decidim-cfj/compare/v1.7.2...v1.7.3) (2025-03-28)


### Bug Fixes

* apply 0.28.5 update for mailer ([e00c3db](https://github.com/codeforjapan/decidim-cfj/commit/e00c3db19eaac1d2b28ec7eb1eee7fe91958133e))
* use mail default template ([d23a167](https://github.com/codeforjapan/decidim-cfj/commit/d23a167cffdba937a5c1c7d3ec7c1a170fbdfde3))

## [1.7.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.7.1...v1.7.2) (2025-03-15)


### Bug Fixes

* add chromium-driver ([a207b4d](https://github.com/codeforjapan/decidim-cfj/commit/a207b4d3cbf9eb696eb400320e3ddfaa972824c6))

## [1.7.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.7.0...v1.7.1) (2025-03-11)


### Bug Fixes

* iframe: allow any domains ([78054c5](https://github.com/codeforjapan/decidim-cfj/commit/78054c51f3175094e8d9458b9f5ce06c81a5f736))

## [1.7.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.6.1...v1.7.0) (2025-03-05)


### Features

* OmniAuth::Logging and subscribe hook ([d764a07](https://github.com/codeforjapan/decidim-cfj/commit/d764a07b2e67466cf30b50b25026f92d32d9411c))


### Bug Fixes

* lint ([47d9880](https://github.com/codeforjapan/decidim-cfj/commit/47d9880becec44d93056e3f4fc3c8fd1542d43a6))
* override links controller escape_url ([de52eb1](https://github.com/codeforjapan/decidim-cfj/commit/de52eb1b7eca6a2d6c1271014d03bd407fac76aa))
* remove installed gem ([aae2dac](https://github.com/codeforjapan/decidim-cfj/commit/aae2dac59a50c868e07f1f40ecf75a34fc2eb767))

## [1.6.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.6.0...v1.6.1) (2025-03-03)


### Bug Fixes

* Hide filter if only a single TreePoint node is present ([b01c7bd](https://github.com/codeforjapan/decidim-cfj/commit/b01c7bd629d75aed62dac6b1a901362c8170d3ce))

## [1.6.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.5.2...v1.6.0) (2025-02-19)


### Features

* add .env.sample ([c84325a](https://github.com/codeforjapan/decidim-cfj/commit/c84325a5116ec4db5bbbb3c7c2abb96e4b6c8c0b))

## [1.5.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.5.1...v1.5.2) (2025-02-18)


### Bug Fixes

* locale for devise and user_extension ([09c0c32](https://github.com/codeforjapan/decidim-cfj/commit/09c0c327c495f262747685a87c1e24d919cbbc15))
* update max_results in highlighted settings ([3215f28](https://github.com/codeforjapan/decidim-cfj/commit/3215f28f5d9e5ad356cb9b73b04bcc2e68d0b4de))

## [1.5.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.5.0...v1.5.1) (2025-02-11)


### Bug Fixes

* `hello` with name ([0548566](https://github.com/codeforjapan/decidim-cfj/commit/0548566058f2660fe6df5929248379b64b462ca7))
* editor_image permissions for process admin ([74d3dbc](https://github.com/codeforjapan/decidim-cfj/commit/74d3dbcf0a15c0f7e23dfbb446b849c2f1317757))
* error ([85bb24d](https://github.com/codeforjapan/decidim-cfj/commit/85bb24da21f8392e039c6c8ab7a5fbfe8b9d4cc5))
* remove Decidim::Amendable::AmendButtonCardCell ([1097032](https://github.com/codeforjapan/decidim-cfj/commit/1097032a31e1974eb9e083e4a0aa9105578cfcc0))

## [1.5.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.4.1...v1.5.0) (2025-02-04)


### Features

* add rake task `i18n_yaml:dump_all` ([de9701b](https://github.com/codeforjapan/decidim-cfj/commit/de9701b47a962af4282e94466f543260b09069cf))
* update decidim 0.28.4 ([982bc86](https://github.com/codeforjapan/decidim-cfj/commit/982bc86c8a4b8017a7e73aecca7ec3b8a2c63140))


### Bug Fixes

* Add translation for following count ([f8ef737](https://github.com/codeforjapan/decidim-cfj/commit/f8ef7373881fe188d86bb5ecfa1ed1f5eb9adb4c))
* decidim.endorsement_buttons_cell.endorse ([fee2a70](https://github.com/codeforjapan/decidim-cfj/commit/fee2a70979b0aed3d3020dbaf1949fc9bbef84d4))
* lint ([1fc7c63](https://github.com/codeforjapan/decidim-cfj/commit/1fc7c6348c708e1a0c3530df079928e504e18a41))
* override CSP settings in all specs ([1e6869f](https://github.com/codeforjapan/decidim-cfj/commit/1e6869fe1fa84fbd4c4e37df80ff5c33c1a369d2))
* suppress warnings in iframe ([e14a309](https://github.com/codeforjapan/decidim-cfj/commit/e14a309f1ace1a321c33a7f4b268fa45823934aa))
* Suppress warnings in server ([8a532d8](https://github.com/codeforjapan/decidim-cfj/commit/8a532d8b8c0178a9fd76f76b140328dd539c11f0))
* Suppress warnings in server ([d32189e](https://github.com/codeforjapan/decidim-cfj/commit/d32189ec83aa68d9084c3442a9de13c36f0d18cc))
* Suppress warnings in server ([bfc1774](https://github.com/codeforjapan/decidim-cfj/commit/bfc177436865ef2e6d42a1a569dbb9f4041faa53))

## [1.4.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.4.0...v1.4.1) (2025-01-30)


### Bug Fixes

* initializer ([d218cdf](https://github.com/codeforjapan/decidim-cfj/commit/d218cdf27899139d90c64e845c80018899043d59))
* user registration ([e13eef7](https://github.com/codeforjapan/decidim-cfj/commit/e13eef73bc1fb0fab9fec72a71f7a361524f490c))

## [1.4.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.3.3...v1.4.0) (2025-01-30)


### Features

* add LINE as SNS ([b587977](https://github.com/codeforjapan/decidim-cfj/commit/b587977137b04ee629684abd269d8d53e5c707e7))


### Bug Fixes

* `process_types` ([67df526](https://github.com/codeforjapan/decidim-cfj/commit/67df526eb375902094f002a6b6a8f6baeb5df29b))
* address help ([fb05693](https://github.com/codeforjapan/decidim-cfj/commit/fb05693442ce8e31027e3f0972ea6a598991dc0d))
* do not add comment_counts if already registered ([cf6a568](https://github.com/codeforjapan/decidim-cfj/commit/cf6a5686b93f2e1c64c46dc1d654579a99167b2d))
* do not show process_types in other organizations ([5662638](https://github.com/codeforjapan/decidim-cfj/commit/56626381cb88420fd43ba5412d2924d258fb090d))
* iframe extension ([ad0bc90](https://github.com/codeforjapan/decidim-cfj/commit/ad0bc90df36bd60df18690ed9255c9a3b77a4c6e))
* ignore files in node_modeles ([e74e579](https://github.com/codeforjapan/decidim-cfj/commit/e74e579d5459d19d52e4196fbb2bdc552c059708))
* link to last comments ([7e0b18c](https://github.com/codeforjapan/decidim-cfj/commit/7e0b18c8c9edd7587bc0f42cd69fc9f471966eec))
* make announcement content_block as default ([78265ec](https://github.com/codeforjapan/decidim-cfj/commit/78265ec2a775e4e5b3be395f94b872a82155a0b9))
* make auto_save_forms disable ([cc82360](https://github.com/codeforjapan/decidim-cfj/commit/cc82360f8fb9cf060dac1b80f1fe2001c906d585))
* make comments_count 3 ([45665e6](https://github.com/codeforjapan/decidim-cfj/commit/45665e65cc5cc9a0fcc7a14b721342a1b310b4ed))
* MapHelper#awesome_map_for returns valid map_center ([b22c400](https://github.com/codeforjapan/decidim-cfj/commit/b22c400e810febd1d08cbc1481ff3df2cdb7d5b3))
* max length of description should be defined in a constant ([50189e6](https://github.com/codeforjapan/decidim-cfj/commit/50189e6c6208f1010bf57660daa5f36ff7c6e6df))
* placeholder for name and email ([b8fdcc4](https://github.com/codeforjapan/decidim-cfj/commit/b8fdcc47fc892cf54bb3dffee3fd03a09d2f94b0))
* remove invalid characters in file_type ([6ee63df](https://github.com/codeforjapan/decidim-cfj/commit/6ee63df691f5cff61bd760ea078e59b96773dc94))
* revert [#69](https://github.com/codeforjapan/decidim-cfj/issues/69) ([89512ac](https://github.com/codeforjapan/decidim-cfj/commit/89512acd05cf7662559e64ea31c0a3f246f1338b))
* rubocop ([07f18ce](https://github.com/codeforjapan/decidim-cfj/commit/07f18ce9243d50c1d7b2cf64a454db8a78059a9f))
* show only visible processes ([687b97f](https://github.com/codeforjapan/decidim-cfj/commit/687b97f1a20af8ea6867406873af021d1339c74e))

## [1.3.3](https://github.com/codeforjapan/decidim-cfj/compare/v1.3.2...v1.3.3) (2024-11-23)


### Bug Fixes

* Use expire_session_after for session, REDIS_CACHE_EXPIRES_IN for cache ([7f5eb63](https://github.com/codeforjapan/decidim-cfj/commit/7f5eb63188ff1956b99ccb8fa0c8ffa4af2eb770))

## [1.3.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.3.1...v1.3.2) (2024-11-23)


### Bug Fixes

* drop bot request ([51d6d51](https://github.com/codeforjapan/decidim-cfj/commit/51d6d51555cda68430245872ee5e312335da7cac))
* drop gptbot access ([b0504db](https://github.com/codeforjapan/decidim-cfj/commit/b0504dba9a6bb378b257a1ba2f02760bd85e87d2))

## [1.3.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.3.0...v1.3.1) (2024-11-07)


### Bug Fixes

* ignore session_store defined in Decidim::Core::Engine ([52a14e8](https://github.com/codeforjapan/decidim-cfj/commit/52a14e80bccf1763ff67c88c553a2764afd722f7))
* refactor session ([0b81968](https://github.com/codeforjapan/decidim-cfj/commit/0b81968e84e0f83366f43426cdd85b8d80b301d5))

## [1.3.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.2.4...v1.3.0) (2024-10-07)


### Features

* update decidim v0.27.9 ([6cdfdee](https://github.com/codeforjapan/decidim-cfj/commit/6cdfdee7aea10154d72b355337bc3085f935a3d9))

## [1.2.4](https://github.com/codeforjapan/decidim-cfj/compare/v1.2.3...v1.2.4) (2024-08-06)


### Bug Fixes

* local docker postgres ([287786f](https://github.com/codeforjapan/decidim-cfj/commit/287786f30ab050c9fd32ade9d4e31f8795e4bd16))
* use `decidim_sanitize_admin` instead of `decidim_escape_translated` ([863bcb7](https://github.com/codeforjapan/decidim-cfj/commit/863bcb756cf9cc4ad9139b84662df8efeb69b28e))
* Use Redis with docker compose ([a97e0ed](https://github.com/codeforjapan/decidim-cfj/commit/a97e0ed328246933bb8e98f863d350b1bc7e1959))

## [1.2.3](https://github.com/codeforjapan/decidim-cfj/compare/v1.2.2...v1.2.3) (2024-07-30)


### Bug Fixes

* update Decidim v0.27.7 ([fdb0a31](https://github.com/codeforjapan/decidim-cfj/commit/fdb0a31250b1a064ba8e8c7d0ca7c3a87d1c74d1))

## [1.2.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.2.1...v1.2.2) (2024-07-28)


### Bug Fixes

* allow to use search with pg_bigm ([698e93e](https://github.com/codeforjapan/decidim-cfj/commit/698e93e7e0c39c2bd63d8d5852b8b9df5cad2f76))

## [1.2.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.2.0...v1.2.1) (2024-07-14)


### Bug Fixes

* remove `urlsafe_csrf_tokens` ([22c09bb](https://github.com/codeforjapan/decidim-cfj/commit/22c09bbc41047cafe5b78298163636cab6e71428))

## [1.2.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.1.2...v1.2.0) (2024-07-10)


### Features

* update destroy organization ([9119ff7](https://github.com/codeforjapan/decidim-cfj/commit/9119ff7416f1ec89463b78354a05323d0479b05a))


### Bug Fixes

* make use_cookies_with_metadata true (same as default) ([d52eaea](https://github.com/codeforjapan/decidim-cfj/commit/d52eaea57ea855c005d61ad3ecd339753f2e06ef))

## [1.1.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.1.1...v1.1.2) (2024-07-08)


### Bug Fixes

* gem version ([2da0587](https://github.com/codeforjapan/decidim-cfj/commit/2da05875f0e05093286168683af5223f2049548f))

## [1.1.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.1.0...v1.1.1) (2024-06-25)


### Bug Fixes

* add Decidim::Verifications::CsvDatum ([d5ad85f](https://github.com/codeforjapan/decidim-cfj/commit/d5ad85f979cb292334b0d941ca3c56340fcbf829))
* delete.rake ([a41ffa2](https://github.com/codeforjapan/decidim-cfj/commit/a41ffa27e7e3e031b48cb67f2fcb209e21474738))
* rubocop ([fe24dab](https://github.com/codeforjapan/decidim-cfj/commit/fe24dabd91ad8c28f987f65e8ad0e1ca46750d81))

## [1.1.0](https://github.com/codeforjapan/decidim-cfj/compare/v1.0.3...v1.1.0) (2024-03-19)


### Features

* add decidim-navigation-maps ([55c318b](https://github.com/codeforjapan/decidim-cfj/commit/55c318b35364b026f6bc97aa53cbeba567ed2a54))
* update decidim-polis ([d3911c8](https://github.com/codeforjapan/decidim-cfj/commit/d3911c8e51cefbac9388be94042a28cfbceaccc3))


### Bug Fixes

* refactor update Gemfile.lock ([b131005](https://github.com/codeforjapan/decidim-cfj/commit/b1310055bb8fca478d7f85e3bde4557310d92ab2))
* remove decidim comments from Dockerfile ([c41c69d](https://github.com/codeforjapan/decidim-cfj/commit/c41c69d3657dd1c220fdf5ae7d18ee943d55d23e))
* remove original decidim-comments; use default one ([51f8354](https://github.com/codeforjapan/decidim-cfj/commit/51f83547d5a739430254b49fc3c29713b04d4ad5))

## [1.0.3](https://github.com/codeforjapan/decidim-cfj/compare/v1.0.2...v1.0.3) (2024-01-16)


### Bug Fixes

* options of Capybara driver ([e17316d](https://github.com/codeforjapan/decidim-cfj/commit/e17316dcfab231e3d451ef3d60eae516a53b9b03))

## [1.0.2](https://github.com/codeforjapan/decidim-cfj/compare/v1.0.1...v1.0.2) (2023-12-15)


### Bug Fixes

* skip test ([31c6ada](https://github.com/codeforjapan/decidim-cfj/commit/31c6ada4798f79d2c295f5f77d00417fd2b75675))
* update docs ([4115fa6](https://github.com/codeforjapan/decidim-cfj/commit/4115fa65d4346e7f57456f1c4f0f3820754bbbf9))

## [1.0.1](https://github.com/codeforjapan/decidim-cfj/compare/v1.0.0...v1.0.1) (2023-11-14)


### Bug Fixes

* deploy action ([1c7ba82](https://github.com/codeforjapan/decidim-cfj/commit/1c7ba8231272f26a251c8fe6413b8856c9a73b7c))

## 1.0.0 (2023-11-13)


### Features

* add break line ([2fc0ca2](https://github.com/codeforjapan/decidim-cfj/commit/2fc0ca22b41da50ef964b177da4437188c4504dd))
* add break line ([efc5a6d](https://github.com/codeforjapan/decidim-cfj/commit/efc5a6d59078b7891adbddd682ad7f0a591a71dd))
* add break line ([1d2f5e3](https://github.com/codeforjapan/decidim-cfj/commit/1d2f5e3cc24d38fee0987d6da5901179e8b80dc0))
* add break line ([5b852d8](https://github.com/codeforjapan/decidim-cfj/commit/5b852d8a75e7a4613a629ce7a82f0c3ee505d701))
* add cdk deploy ([027d21c](https://github.com/codeforjapan/decidim-cfj/commit/027d21cdd876bd8523a13df89c7af81c8d7dd3bb))
* add comment orderable params ([cec48d2](https://github.com/codeforjapan/decidim-cfj/commit/cec48d297ddbb3a56e4301287512c103ec37d070))
* add curl ([512c4c1](https://github.com/codeforjapan/decidim-cfj/commit/512c4c1c47af992d192b37bb0404aadf0e65835a))
* add decidim commets spec ([f3c4aba](https://github.com/codeforjapan/decidim-cfj/commit/f3c4aba65042766f6b30f9c97ff8ad9cbba71ba3))
* add decidim migrate ([6bd4d1f](https://github.com/codeforjapan/decidim-cfj/commit/6bd4d1fa17c7244a1573eafb2bf498333c97cdd3))
* add geo cording osm ([72cfb20](https://github.com/codeforjapan/decidim-cfj/commit/72cfb206603668000a7376fedc5eb46104b909b0))
* add missing migrate file ([9cfddd3](https://github.com/codeforjapan/decidim-cfj/commit/9cfddd37bbfc6a98cba4bc20850fad6e2281934c))
* add print css ([ce7477d](https://github.com/codeforjapan/decidim-cfj/commit/ce7477d4c7510f935da178fa5626d7578ba787aa))
* add puma_worker_killer ([3c35f0b](https://github.com/codeforjapan/decidim-cfj/commit/3c35f0b3facffcee125eb5ea1dc1801601884924))
* add puma_worker_killer config ([6b801a1](https://github.com/codeforjapan/decidim-cfj/commit/6b801a1ae7cd0410a1708cf3e781ca12eca4f293))
* add replace to null decidim_organization command ([ea559b3](https://github.com/codeforjapan/decidim-cfj/commit/ea559b33afbf06eed69b3342125d000c551c1856))
* add replace to null decidim_proposals command ([0037abe](https://github.com/codeforjapan/decidim-cfj/commit/0037abee5c6f42fcc3b72c99bb971e2f072a2840))
* add replace to null ParticipatoryProcess command ([64da281](https://github.com/codeforjapan/decidim-cfj/commit/64da28192ff22fdd5f4639dc971116644d4b26e7))
* add slack env ([67895f7](https://github.com/codeforjapan/decidim-cfj/commit/67895f72a3d11671c6aac68d99157a559474e8b5))
* add support for heic format ([44aff59](https://github.com/codeforjapan/decidim-cfj/commit/44aff59371a518b391e7f28a5ede8c1d9026f0f3))
* add working_dir ([2b06cc2](https://github.com/codeforjapan/decidim-cfj/commit/2b06cc26a81b69105325fa15f0f0df7fdf38a3a2))
* apply new editor changes ([01bc7b2](https://github.com/codeforjapan/decidim-cfj/commit/01bc7b2d4a5b0077f8c373e77b3ea0b2f747b9f0))
* build_images workflow ([03a716c](https://github.com/codeforjapan/decidim-cfj/commit/03a716cabe6acf6177fd2d1e578ad1bf052b3992))
* change term_customizer branch ([0566f36](https://github.com/codeforjapan/decidim-cfj/commit/0566f360024cf8664933df6e8c67eea72106c63d))
* create local docker nginx conf ([f76f4c4](https://github.com/codeforjapan/decidim-cfj/commit/f76f4c4ef79f199ad2a9a6191c93b3fae18446bc))
* create replace_to_null.rake ([dc20afa](https://github.com/codeforjapan/decidim-cfj/commit/dc20afa73dbf1c0dd9e54ecf01289f6816f74e56))
* fix [#399](https://github.com/codeforjapan/decidim-cfj/issues/399) add html editor ([fd05ee7](https://github.com/codeforjapan/decidim-cfj/commit/fd05ee7d5c84797188e59e87af9f34795795e82c))
* fix awesome_admin.js loading point ([3ce097e](https://github.com/codeforjapan/decidim-cfj/commit/3ce097eae8eefe28882076d2ddfa86968d301d4c))
* remove build_image workflow ([44f2aae](https://github.com/codeforjapan/decidim-cfj/commit/44f2aaed63fda44a78aa140853bbd8a716d8d9db))
* update CHANGELOG.md ([348457c](https://github.com/codeforjapan/decidim-cfj/commit/348457cb3e91744b96b9b6349def0ad61ee0f1da))
* update CHANGELOG.md ([c177955](https://github.com/codeforjapan/decidim-cfj/commit/c1779550b69cdc543d84913c53ccc675dce5bdc5))
* update decidim v0.27.3 ([2b805fe](https://github.com/codeforjapan/decidim-cfj/commit/2b805feee8e3b1d115931d54c16865f98c9cd5b3))
* update decidim version ([7f052b8](https://github.com/codeforjapan/decidim-cfj/commit/7f052b8c8486291547ecb8be9ce7829d39d2b472))
* update decidim_user_extension ([50a53dd](https://github.com/codeforjapan/decidim-cfj/commit/50a53dd62e30a8c64ca46ed70a7101226c5e93e7))
* update decidim-comments v0.27.3 ([73e7f5f](https://github.com/codeforjapan/decidim-cfj/commit/73e7f5fd0667ee5f8a0ab456ad74dbb556d42ae9))
* update decidim-comments v0.27.4 ([ceac57f](https://github.com/codeforjapan/decidim-cfj/commit/ceac57f8aeb7171bf2a1a0df19883230a5da8ebf))
* update decidim-user_extention ([2018884](https://github.com/codeforjapan/decidim-cfj/commit/2018884df0c6bc0d38ba1a221f16e1cd3bb70d7f))
* update Dockerfile ([62628c2](https://github.com/codeforjapan/decidim-cfj/commit/62628c2c093b8f38020dbc1d4e4f1c56a1620042))
* update locales ([f6d4f83](https://github.com/codeforjapan/decidim-cfj/commit/f6d4f83aa63c91b531f9bb79d300775aec39eec0))
* update packages ([64aab2e](https://github.com/codeforjapan/decidim-cfj/commit/64aab2e515462fda972b5d0a1f5883a745592257))
* update packages ([9d4d43e](https://github.com/codeforjapan/decidim-cfj/commit/9d4d43ef5a2b787f42c0eab7b498f95489220b48))
* update production v0252 ([87fdf66](https://github.com/codeforjapan/decidim-cfj/commit/87fdf668e0c93332433e597564085117876c9315))
* update sidekiq version ([7a6381f](https://github.com/codeforjapan/decidim-cfj/commit/7a6381f27765b7aeca9049023634004b1468d350))
* update term-customizer ([9aebf7f](https://github.com/codeforjapan/decidim-cfj/commit/9aebf7fb9cc8b30db4ae9a380aea442447f7cd98))
* update term-customizer branch ([4ea0eb0](https://github.com/codeforjapan/decidim-cfj/commit/4ea0eb0a91e1f528970e65be09a71ec18d5258fc))
* update version ([488ed12](https://github.com/codeforjapan/decidim-cfj/commit/488ed12c440f4f797eb8dc572ac816811468ee7c))
* use build-push-action ([7d86ed5](https://github.com/codeforjapan/decidim-cfj/commit/7d86ed5ba0b57614faddd798e3bbc14ce5e22a2a))


### Bug Fixes

* [#401](https://github.com/codeforjapan/decidim-cfj/issues/401) remove visibility column ([1a2084b](https://github.com/codeforjapan/decidim-cfj/commit/1a2084bc0d0254576f5ac80ee58b600468573646))
* 446; set `max_complexity` after initializers ([4adbf24](https://github.com/codeforjapan/decidim-cfj/commit/4adbf24f04480826d543fd07c95dc667ecfff5fb))
* action add secret ([f1524e7](https://github.com/codeforjapan/decidim-cfj/commit/f1524e76182b200494acf6985ed8b22ea5321531))
* action output name ([246679e](https://github.com/codeforjapan/decidim-cfj/commit/246679e8382aa25204db9b364aa087df80ad0b11))
* action output step name ([2297bda](https://github.com/codeforjapan/decidim-cfj/commit/2297bda8fd402168865bf2703345e58e3d61fdfa))
* add action needs ([a553285](https://github.com/codeforjapan/decidim-cfj/commit/a553285a64955cd611cb8d1c0f93193ce8d567e2))
* add curl to container ([843194d](https://github.com/codeforjapan/decidim-cfj/commit/843194d847be5518f368264e4fb5bbe6517e3fd8))
* add libs ([bfbfff3](https://github.com/codeforjapan/decidim-cfj/commit/bfbfff34856529c799c788b46d0b62414582b8e7))
* allow MIME types of HEIF families ([23710c4](https://github.com/codeforjapan/decidim-cfj/commit/23710c444db2d50435004ba0b520a529742648e9))
* allow multiple format of HEIF ([184c0b1](https://github.com/codeforjapan/decidim-cfj/commit/184c0b1b907389cd51fa4f0504de3a08f1900b38))
* allow options in `preview` ([b4c3d57](https://github.com/codeforjapan/decidim-cfj/commit/b4c3d576b668850686958e895c736ed7f40baac6))
* build_images workflow ([a0de095](https://github.com/codeforjapan/decidim-cfj/commit/a0de09577a04bf527bb67c0f7bc100d5e79fc0bd))
* build_images workflow ([66ce7e0](https://github.com/codeforjapan/decidim-cfj/commit/66ce7e0f4c6b6adbe6151a81b3b71ff389c592b5))
* command initialized error ([07b46e5](https://github.com/codeforjapan/decidim-cfj/commit/07b46e5bfbeaa830d44d15ded520d46f583da3f0))
* cookie_orderable.rb ([a11267d](https://github.com/codeforjapan/decidim-cfj/commit/a11267d308fddca19e8c3f398dfa213ac55b4564))
* deploy.yml ([cc88e28](https://github.com/codeforjapan/decidim-cfj/commit/cc88e28c33483fd48f3114ef10d4032ed9bba53d))
* deploy.yml version ([5b7fd5d](https://github.com/codeforjapan/decidim-cfj/commit/5b7fd5d451f0fae8fff7ef24c7424b70ef18570f))
* deployments nginx conf ([cad7aba](https://github.com/codeforjapan/decidim-cfj/commit/cad7abafdc7e52d1fa5dbf1e9bb52f4166bfeddf))
* docker file copy point ([652ca2b](https://github.com/codeforjapan/decidim-cfj/commit/652ca2baa5802d6a3b6b332298f7ba48d0a2f659))
* docker ignore ([17a6ff7](https://github.com/codeforjapan/decidim-cfj/commit/17a6ff7180179355f4b725e470717a958a1d4f55))
* Dockerfile ([d239c03](https://github.com/codeforjapan/decidim-cfj/commit/d239c037daf1ed81bfb2cac5e265d16df02aa07b))
* error ([01f9552](https://github.com/codeforjapan/decidim-cfj/commit/01f9552007bf6a66cb1edda1f12306507f46e692))
* force to use ImageProcessing ([c1ce6e8](https://github.com/codeforjapan/decidim-cfj/commit/c1ce6e84b8f527bf6b5f5258dcfac585d148aac0))
* html editor ([75fe075](https://github.com/codeforjapan/decidim-cfj/commit/75fe075f4677f09f61cb4c75aa80b8f4d2fb8626))
* lint ([5197479](https://github.com/codeforjapan/decidim-cfj/commit/51974792c2dac1825847306b7e8589008ca72a60))
* lint ([9affdeb](https://github.com/codeforjapan/decidim-cfj/commit/9affdeb5aa236e3ef5465c7b53091a1b3e1a1536))
* lint ([0f16659](https://github.com/codeforjapan/decidim-cfj/commit/0f166592f0c2efda0244443105f176efb3121040))
* module name ([b6e13b1](https://github.com/codeforjapan/decidim-cfj/commit/b6e13b1d0f870220e3df25d5569049e1bd6ffcff))
* nginx conf ([34ce786](https://github.com/codeforjapan/decidim-cfj/commit/34ce78617ce3c160fdb1d20d5a95d4fe77ae8070))
* remove cookie_orderable.rb ([f94258c](https://github.com/codeforjapan/decidim-cfj/commit/f94258c99ed008a53a2092cb898c43181138f44f))
* remove mimemagic ([e2baeaf](https://github.com/codeforjapan/decidim-cfj/commit/e2baeaf0b4ee03bbaf13beb3c9402f3dd389b300))
* remove proposals orderable param ([70656a8](https://github.com/codeforjapan/decidim-cfj/commit/70656a8074144918b1c9e25f82f073649f25b53f))
* remove unused param ([2871c0d](https://github.com/codeforjapan/decidim-cfj/commit/2871c0dbb06d4f87e40b021bd12667813e8cdec8))
* remove unused yml ([1cee657](https://github.com/codeforjapan/decidim-cfj/commit/1cee657268aba99ff8c25e816957125d01e9f2ad))
* rubocop ([ab18105](https://github.com/codeforjapan/decidim-cfj/commit/ab18105a14953a9542e6ae070962bfa0ddc14e3f))
* some bug ([e042f4d](https://github.com/codeforjapan/decidim-cfj/commit/e042f4dcce085de750c42b6809722f5d69a84470))
* user upload image error ([36e9c63](https://github.com/codeforjapan/decidim-cfj/commit/36e9c63c10cd85c9ee0e952f0991fb4c03f134b2))
* yml ([7129de0](https://github.com/codeforjapan/decidim-cfj/commit/7129de0a01af2dd2b1002f8be7e3c56f164f03c6))


### Reverts

* 210; Fixed in v0.25.5 ([274f858](https://github.com/codeforjapan/decidim-cfj/commit/274f858168423808afba2ffaca41e420a321bf59))
* 366 ([e3118c5](https://github.com/codeforjapan/decidim-cfj/commit/e3118c54f5bb228a6b6d61f9a7a43c96c6387fce))

## [v0.25.2-2022-11-08](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.25.2-2022-11-08)

### Added
- Add notification to slack [#452](https://github.com/codeforjapan/decidim-cfj/pull/452)
- Add task comment:remove_orphans [#454](https://github.com/codeforjapan/decidim-cfj/pull/454)
- Add comments for Decidim::ImageUploader in UPGRADE.md [#458](https://github.com/codeforjapan/decidim-cfj/pull/458)
- feat: add slack env [#459](https://github.com/codeforjapan/decidim-cfj/pull/459)
- feat: add print css [#460](https://github.com/codeforjapan/decidim-cfj/pull/460)

### Changed
- refactor: change image upload size limit [#455](https://github.com/codeforjapan/decidim-cfj/pull/455)


### Fixed
- locale: fix term census [#456](https://github.com/codeforjapan/decidim-cfj/pull/456)
- locale: fix collaborative_draft [#457](https://github.com/codeforjapan/decidim-cfj/pull/457)

## [v0.25.2-2022-10-25](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.25.2-2022-10-25)

### Added
- feat: add support for heic format [#438](https://github.com/codeforjapan/decidim-cfj/pull/438)
- Make frequncy of puma-worker-killer 60(sec) [#451](https://github.com/codeforjapan/decidim-cfj/pull/451)

### Changed
- Update actions/checkout and actions/setup-node [#441](https://github.com/codeforjapan/decidim-cfj/pull/441)

### Fixed
- Fix nginx.conf; add $proxy_port to Host header [#440](https://github.com/codeforjapan/decidim-cfj/pull/440)
- Fix/production nginx.conf [#442](https://github.com/codeforjapan/decidim-cfj/pull/442)
- hotfix: deployments nginx conf [#443](https://github.com/codeforjapan/decidim-cfj/pull/443)
- Refactor/some fix [#444](https://github.com/codeforjapan/decidim-cfj/pull/444)
- fix: user upload image error [#445](https://github.com/codeforjapan/decidim-cfj/pull/445)
- Fix #446; set max_complexity after initializers [#450](https://github.com/codeforjapan/decidim-cfj/pull/450)


## [v0.25.2-2022-09-29](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.25.2-2022-09-29)

### Added
- feat: add replace to null ParticipatoryProcess command [#423](https://github.com/codeforjapan/decidim-cfj/pull/423)
- feat: add replace to null decidim_proposals command [#436](https://github.com/codeforjapan/decidim-cfj/pull/436)

### Changed
- Remove ProcessParticipatorySpacePrivateUserImportCsv [#428](https://github.com/codeforjapan/decidim-cfj/pull/428)
- Add some items in UPGRADE.md [#431](https://github.com/codeforjapan/decidim-cfj/pull/431)
- Remove _main_footer.html.erb patch file; already fixed in #138 [#435](https://github.com/codeforjapan/decidim-cfj/pull/435)

### Fixed
- Revert #210; Fixed in v0.25.2 [#429](https://github.com/codeforjapan/decidim-cfj/pull/429)
- Fix paths in UPGRADE.md [#430](https://github.com/codeforjapan/decidim-cfj/pull/430)
- doc: Remove fixed(removed) files in UPGRADE.md [#432](https://github.com/codeforjapan/decidim-cfj/pull/432)

## [v0.25.2-2022-09-16](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.25.2-2022-09-16)

### Added
- Set max_complexity of GraphQL::Schema [#426](https://github.com/codeforjapan/decidim-cfj/pull/426)

## [v0.25.2-2022-09-15](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.25.2-2022-09-15)

### Added
- feat: add replace to null ParticipatoryProcess command [#423](https://github.com/codeforjapan/decidim-cfj/pull/423)

## [v0.25.2-2022-09-09](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.25.2-2022-09-09)

### Added
- feat: add curl [#419](https://github.com/codeforjapan/decidim-cfj/pull/419)

### Changed
- GitHub Actions: Add node and yarn [#416](https://github.com/codeforjapan/decidim-cfj/pull/416)
- GitHub Actions: Use cache [#418](https://github.com/codeforjapan/decidim-cfj/pull/418)
- feat: add replace to null decidim_organization command [#420](https://github.com/codeforjapan/decidim-cfj/pull/420)

## [v0.25.2-2022-09-06-2](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.25.2-2022-09-06-2)
- Fix Decidim::Debates::Form [#415](https://github.com/codeforjapan/decidim-cfj/pull/415)

## [v0.25.2-2022-09-06](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.25.2-2022-09-06)

### Fixed
- fix: deploy.yml version [#414](https://github.com/codeforjapan/decidim-cfj/pull/414)

## [v0.25.2-2022-09-05](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.25.2-2022-09-05)

### Added
- feat: add LINE login [#404](https://github.com/codeforjapan/decidim-cfj/pull/404)
- Add a cookie param for comment order [#409](https://github.com/codeforjapan/decidim-cfj/pull/409)

### Changed
- LINE login: default is false [#406](https://github.com/codeforjapan/decidim-cfj/pull/406)
- Use cookie only with agreement [#410](https://github.com/codeforjapan/decidim-cfj/pull/410)

### Fixed
- typo: sytem -> system [#411](https://github.com/codeforjapan/decidim-cfj/pull/411)

## [v0.24.3-2022-08-02](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.24.3-2022-08-02)

### Fixed
- fix: #401 remove visibility column [#402](https://github.com/codeforjapan/decidim-cfj/pull/402)

## [v0.24.3-2022-06-01](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.24.3-2022-06-01)

### Added
- Add Decidim::TermCustomer [#355](https://github.com/codeforjapan/decidim-cfj/pull/355)
- add rake task [#383](https://github.com/codeforjapan/decidim-cfj/pull/383)

### Changed
- Use Engine for user_extension modulee [#229](https://github.com/codeforjapan/decidim-cfj/pull/229)

- ### Fixed
Fix quill-html-edit-button (#377) [#379](https://github.com/codeforjapan/decidim-cfj/pull/379)

## [v0.24.3-2022-04-14](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.24.3-2022-04-14)

### Added
- Add JA locale data for verification [#367](https://github.com/codeforjapan/decidim-cfj/pull/367)

### Fixed
- Fix AuthorizeUser; "Fix verification report with multitenants" [#366](https://github.com/codeforjapan/decidim-cfj/pull/366)

## [v0.24.3-2022-04-11](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.24.3-2022-04-11)

### Fixed
- Fix error in /debates/versions [#361](https://github.com/codeforjapan/decidim-cfj/pull/361)
- Fix undefined local variable or method component error [#363](https://github.com/codeforjapan/decidim-cfj/pull/363)

## [v0.24.3-2022-04-08](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.24.3-2022-04-08)

### Added
- Feedback from decidim/decidim v0.24.3 [#329](https://github.com/codeforjapan/decidim-cfj/pull/329)

### Fixed
- Reset Decidim::ApplicationUploader#validate_inside_organization to original definition [#324](https://github.com/codeforjapan/decidim-cfj/pull/324)
- Fixed not to be displayed when the history is too large [#359](https://github.com/codeforjapan/decidim-cfj/pull/359)
- Fix GitHub Actions: move env, no need bundler  [#360](https://github.com/codeforjapan/decidim-cfj/pull/360)

### Changed
- update decidim v0.24.3  [#312](https://github.com/codeforjapan/decidim-cfj/pull/312)
- update production environment name  [#356](https://github.com/codeforjapan/decidim-cfj/pull/356)

## [v0.23.5-2022-03-06](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.23.5-2022-03-06)

### Fixed
- chore: disabled SQLi_BODY rule on waf for uploading image [#343](https://github.com/codeforjapan/decidim-cfj/pull/343)
- Fix translation: Is visible duplicate  [#349](https://github.com/codeforjapan/decidim-cfj/pull/349)

### Changed
- Allow to change DB name in dev/test [#342](https://github.com/codeforjapan/decidim-cfj/pull/342)
- use aws ses ap-northeast-1 region [#346](https://github.com/codeforjapan/decidim-cfj/pull/346)
- Update newrelic_rpm gem [#347](https://github.com/codeforjapan/decidim-cfj/pull/347)
- Remove search box [#348](https://github.com/codeforjapan/decidim-cfj/pull/348)

## [v0.23.5-2022-02-22](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.23.5-2022-02-22)

### Added
- add new script [#318](https://github.com/codeforjapan/decidim-cfj/pull/318)
- Add UPGRADE.md [#326](https://github.com/codeforjapan/decidim-cfj/pull/326)

### Fixed
- Fixed #24 in original Decidim [#328](https://github.com/codeforjapan/decidim-cfj/pull/328)
- Redirect https://www.diycities.jp/ to Metadecidim Japan [#338](https://github.com/codeforjapan/decidim-cfj/pull/338)

### Changed
- Reset Decidim::ApplicationUploader#validate_inside_organization to original definition [#324](https://github.com/codeforjapan/decidim-cfj/pull/324)
- Update docs/UPGRADE.md [#330](https://github.com/codeforjapan/decidim-cfj/pull/330)
- Add CookieOrderable; store proposals orders in cookies [#331](https://github.com/codeforjapan/decidim-cfj/pull/331)
- Improved input form; year of birth and name (added input restrictions and input support) [#335](https://github.com/codeforjapan/decidim-cfj/pull/335)
- Appropriate line breaks for long comments (alphabet, etc.) [#337](https://github.com/codeforjapan/decidim-cfj/pull/337)

## [v0.23.5-2022-01-17](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.23.5-2022-01-17)

### Fixed
- Fix [#304](https://github.com/codeforjapan/decidim-cfj/issues/304); ignore seeds of DecidimAwesome [#305](https://github.com/codeforjapan/decidim-cfj/pull/305)
- Fix db:seed in docker [#306](https://github.com/codeforjapan/decidim-cfj/pull/306)
- Fix Translation [#313](https://github.com/codeforjapan/decidim-cfj/pull/313)
- Updated translation file for Decidim Awesome [#315](https://github.com/codeforjapan/decidim-cfj/pull/315)
- fix url & remove OriginPath [#321](https://github.com/codeforjapan/decidim-cfj/pull/321)

### Changed
- Extended CloudWatch application log retention period[#308](https://github.com/codeforjapan/decidim-cfj/pull/308)
- chore: enabled AWSManagedRulesCommonRuleSet on AWS WAF [#314](https://github.com/codeforjapan/decidim-cfj/pull/314)

## [v0.23.5-2021-11-08](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.23.5-2021-11-08)

### Fixed
- Fix messages endorsement in JA [#299](https://github.com/codeforjapan/decidim-cfj/pull/299)

## [v0.23.5-2021-10-31](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.23.5-2021-10-31)

### Added
- chore: add kinesis firehose for waf log [#283](https://github.com/codeforjapan/decidim-cfj/pull/283)

### Fixed
- Fix limit for Decidim::Comments::SortedCommments [#298](https://github.com/codeforjapan/decidim-cfj/pull/298)
- Update changelog & hotfix release [#297](https://github.com/codeforjapan/decidim-cfj/pull/297)

## [v0.23.5-2021-10-27](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.23.5-2021-10-27)

### Added
- chore: add cloud formation of waf [#280](https://github.com/codeforjapan/decidim-cfj/pull/280)
- Support Decidim::DecidimAwesome [#1](https://github.com/ayuki-joto/decidim-cfj/pull/1)

### Changed
- Feature/update decidim v0.23.5 [#223](https://github.com/codeforjapan/decidim-cfj/pull/223)
- Fix message of mark_all_as_read [#284](https://github.com/codeforjapan/decidim-cfj/pull/284)
- upgrade instance type to t2.medium [#287](https://github.com/codeforjapan/decidim-cfj/pull/287)
- Update production environment name [#291](https://github.com/codeforjapan/decidim-cfj/pull/291)
- chore: fix cloud front CustomOrigin timeout 30s -> 60s [#295](https://github.com/codeforjapan/decidim-cfj/pull/295)

### Fixed
- fix: delete public docker volume for cache [#275](https://github.com/codeforjapan/decidim-cfj/pull/275)
- Optimize queries in Decidim::ResourceVersionsHelper.resource_version [#289](https://github.com/codeforjapan/decidim-cfj/pull/289)
- Fix translation versions.resource_version.of_version [#290](https://github.com/codeforjapan/decidim-cfj/pull/290)
- Add comments about height/width of the image instead of file size [#293](https://github.com/codeforjapan/decidim-cfj/pull/293)
- Use 円 instead of YEN mark [#294](https://github.com/codeforjapan/decidim-cfj/pull/294)
- Support HtmlEditButton for Quill editor in DecidimAwesome [#2](https://github.com/ayuki-joto/decidim-cfj/pull/2)
- Show limited number of comments, add "show all comments" button [#4](https://github.com/ayuki-joto/decidim-cfj/pull/4), [#5](https://github.com/ayuki-joto/decidim-cfj/pull/5)
- Fix show comments [#6](https://github.com/ayuki-joto/decidim-cfj/pull/6)
- Do not hide the button while loading comments [#7](https://github.com/ayuki-joto/decidim-cfj/pull/7)


### Developer improvements
- docs: move markdown document to docs [#273](https://github.com/codeforjapan/decidim-cfj/pull/273)
- fix: change cache policy name to by environment [#277](https://github.com/codeforjapan/decidim-cfj/pull/277)
- chore: remove glacier life cycle on cloud front log s3 [#282](https://github.com/codeforjapan/decidim-cfj/pull/282)


## [v0.23.0-2021-08-07-01](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.23.0-2021-08-07-01)

### Fixed
- Fix locale file: decidim.errors.not_found.content_doesnt_exist [#262](https://github.com/codeforjapan/decidim-cfj/pull/262)
- Fix #268; add locale for debate_closed [#269](https://github.com/codeforjapan/decidim-cfj/pull/269)
- Fix fallbacks of i18n; use both :ja and :en [#270](https://github.com/codeforjapan/decidim-cfj/pull/270)

### Developer improvements
- fix typo decidem -> decidim on NEW_RELIC_APP_NAME [#248](https://github.com/codeforjapan/decidim-cfj/pull/248)
- enabled spot instance on staging environment [#251](https://github.com/codeforjapan/decidim-cfj/pull/251)
- add VPC & subnets Cloud Formation & INFRA.md [#249](https://github.com/codeforjapan/decidim-cfj/pull/249)
- add environment variable by SSM on ebextensions [#245](https://github.com/codeforjapan/decidim-cfj/pull/245)
- Turn off New Relic except production [#258](https://github.com/codeforjapan/decidim-cfj/pull/258)
- change auto scale trigger to Average from Maximum [#265](https://github.com/codeforjapan/decidim-cfj/pull/265)

## [v0.23.0-2021-07-28](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.23.0-2021-07-28)

### Developer improvements
- Update robots txt [#266](https://github.com/codeforjapan/decidim-cfj/pull/266)

## [v0.23.0-2021-06-22](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.23.0-2021-06-22)

### Developer improvements

- update ecr lifecycle policy to expire old tag [#243](https://github.com/codeforjapan/decidim-cfj/pull/243)
- enabled auto eb platform update on staging [#242](https://github.com/codeforjapan/decidim-cfj/pull/242)
- decrease sidekiq worker 6 -> 3 [#244](https://github.com/codeforjapan/decidim-cfj/pull/244)
- add sidkiq&nginx docker image on eb [#235](https://github.com/codeforjapan/decidim-cfj/pull/235)
- Add Changelog (CHANGELOG.md) [#238](https://github.com/codeforjapan/decidim-cfj/pull/238)

## [v0.23.0-2021-5-31](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.23.0-2021-5-31)

### Fixed

- Fix locale file of proposals [#233](https://github.com/codeforjapan/decidim-cfj/issues/233)

## [v0.23.0-2021-5-24](https://github.com/codeforjapan/decidim-cfj/releases/tag/v0.23.0-2021-5-24)

### Developer improvements

- production deploy by GitHub Actions [#232](https://github.com/codeforjapan/decidim-cfj/pull/232)
