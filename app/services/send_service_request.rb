class SendServiceRequest
  SERVICES = %w[TMDB].freeze # TODO: make service handler mapper

  class ServiceNotFoundError < StandardError; end

  def initialize(service_name:, operation:, params:)
    @service_name = service_name
    @operation = operation
    @params = params
  end

  def perform
    raise ServiceNotFoundError unless SERVICES[@service_name]

    SERVICES[@service_name].public_send(@operation, @params)
  end
end
