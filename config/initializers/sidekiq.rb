# frozen_string_literal: true

require "sidekiq"

# Sidekiq's default error handler logs the context of the error with it,
# including the job arguments, such as the raw tokens of Devise mails, and the
# message of the exception stored by the retry. This one passes it only the
# keys and the job metadata known to be safe, plus the ActiveJob class and id to
# tie the entry to the ActiveJob logs. The exception message itself is still
# logged, as before.
module SidekiqErrorContextFilter
  CONTEXT_KEYS = [:context, :job, :hook, :event].freeze
  JOB_KEYS = %w(class wrapped jid queue retry_count error_class created_at enqueued_at).freeze

  def self.install(config)
    config.error_handlers.delete(Sidekiq::Config::ERROR_HANDLER)
    config.error_handlers << self unless config.error_handlers.include?(self)
  end

  # Sidekiq 8 calls an error handler with the exception, the context and the
  # config.
  def self.call(exception, context, config = Sidekiq.default_configuration)
    Sidekiq::Config::ERROR_HANDLER.call(exception, filter(context), config)
  end

  def self.filter(context)
    context = context.slice(*CONTEXT_KEYS)
    job = context[:job]
    return context unless job.is_a?(Hash)

    context.merge(job: job.slice(*JOB_KEYS).merge("args" => filter_args(job["args"])))
  end

  def self.filter_args(args)
    Array(args).map do |arg|
      arg.is_a?(Hash) ? arg.slice("job_class", "job_id").merge("arguments" => "[FILTERED]") : "[FILTERED]"
    end
  end
end

# The default formatter of Sidekiq 8 colors the level with escape sequences,
# which CloudWatch Logs shows as they are. The web processes log through it too.
Sidekiq.default_configuration.logger.formatter = Sidekiq::Logger::Formatters::Plain.new

Sidekiq.configure_server { |config| SidekiqErrorContextFilter.install(config) }
