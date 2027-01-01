# frozen_string_literal: true

require "rails_helper"

RSpec.describe "sidekiq initializer" do
  let(:token) { "secret-token-value" }
  let(:other_handler) { ->(_exception, _context, _config) {} }
  let(:sidekiq_config) { Sidekiq.default_configuration }
  let!(:original_handlers) { sidekiq_config.error_handlers.dup }
  let!(:original_formatter) { sidekiq_config.logger.formatter }

  after do
    sidekiq_config.error_handlers.replace(original_handlers)
    sidekiq_config.logger.formatter = original_formatter
  end

  describe "SidekiqErrorContextFilter.install" do
    before do
      sidekiq_config.error_handlers.replace([other_handler, Sidekiq::Config::ERROR_HANDLER])
      SidekiqErrorContextFilter.install(sidekiq_config)
      SidekiqErrorContextFilter.install(sidekiq_config)
    end

    it "replaces only the default error handler, once" do
      expect(sidekiq_config.error_handlers).to eq([other_handler, SidekiqErrorContextFilter])
    end
  end

  # Sidekiq.configure_server only yields in a Sidekiq process, which
  # Sidekiq.server? tells from Sidekiq::CLI being defined.
  describe "booting a Sidekiq server" do
    before do
      sidekiq_config.error_handlers.replace([Sidekiq::Config::ERROR_HANDLER])
      allow(Sidekiq).to receive(:server?).and_return(true)
      load Rails.root.join("config/initializers/sidekiq.rb")
    end

    it "installs the filter in place of the default error handler" do
      expect(sidekiq_config.error_handlers).to eq([SidekiqErrorContextFilter])
    end
  end

  describe "loading the initializer" do
    before do
      sidekiq_config.logger.formatter = Sidekiq::Logger::Formatters::Pretty.new
      load Rails.root.join("config/initializers/sidekiq.rb")
    end

    it "logs without colors, in the web processes too" do
      expect(sidekiq_config.logger.formatter).to be_a(Sidekiq::Logger::Formatters::Plain)
    end
  end

  # Errors go through Sidekiq's own dispatch, which passes the config.
  describe "logging an error" do
    let(:output) { StringIO.new }
    let(:config) do
      Sidekiq::Config.new.tap do |config|
        config.logger = Sidekiq::Logger.new(output).tap { |logger| logger.formatter = Sidekiq::Logger::Formatters::Plain.new }
        SidekiqErrorContextFilter.install(config)
      end
    end
    let(:args) do
      [{
        "job_class" => "ActionMailer::MailDeliveryJob",
        "job_id" => "job-1",
        "arguments" => ["Decidim::DecidimDeviseMailer", "invitation_instructions", { "args" => [{ "token" => token }, [token]] }]
      }]
    end
    let(:job) do
      {
        "class" => "Sidekiq::ActiveJob::Wrapper",
        "wrapped" => "ActionMailer::MailDeliveryJob",
        "jid" => "abc",
        "queue" => "mailers",
        "args" => args,
        "retry_count" => 2,
        "error_class" => "ArgumentError",
        "error_message" => "Invalid token: #{token}",
        "error_backtrace" => "compressed #{token}",
        "custom_tag" => token
      }
    end
    let(:context) { { context: "Job raised exception", job:, jobstr: Sidekiq.dump_json(job), other: token } }

    before { config.handle_exception(StandardError.new("boom"), context) }

    it "logs neither the arguments nor the stored error message" do
      expect(output.string).not_to include(token)
      expect(output.string).to include("boom (StandardError)")
    end

    it "keeps the job metadata and the ActiveJob class and id" do
      expect(output.string).to include("abc", "mailers", "\"error_class\" => \"ArgumentError\"", "\"retry_count\" => 2", "ActionMailer::MailDeliveryJob", "job-1")
    end

    context "with a plain Sidekiq job" do
      let(:args) { [token, { "nested" => [token] }] }

      it "does not log its arguments" do
        expect(output.string).not_to include(token)
      end
    end
  end
end
