module RedisEntitiesManagement
  extend ActiveSupport::Concern

  private

  def create_user_request(action:, poll_id: nil)
    # binding.pry
    last_request_id = last_user_request_key(message_user_id)&.split(":")&.[](1)

    payload = {
      user: {id: message_user_id, username: message_user_hash.dig("username")},
      date: @payload["date"],
      last_action: action,
      actions_history: action,
      polls: []
    }

    payload[:polls] << poll_id if poll_id.present?

    payload_name = "request:#{last_request_id.to_i + 1}:user:#{message_user_id}"
    REDIS_CURRENT.set(payload_name, payload.to_json)
  end

  def update_user_request(action:, poll_id: nil)
    # binding.pry

    request_key = last_user_request_key(message_user_id)
    existing_request = request_key && REDIS_CURRENT.get(request_key)

    return create_user_request(action: action, poll_id: poll) unless existing_request.present?

    request = JSON.parse(existing_request)
    request["actions_history"] << ", " << action
    request["polls"] << poll_id if poll_id.present?
    REDIS_CURRENT.set(request_key, request.to_json)
  end

  def message_user_hash
    @message_user ||= @payload.dig("from")
  end

  def message_user_id
    @message_user["id"]
  end

  def last_user_request_key(user_id) # TODO: maybe add double pipe here since we won't create new requests within method usage scope
    user_id.present? && REDIS_CURRENT
      .keys("*#{user_id}*")
      .max { |a, b| a.split(":")[1] <=> b.split(":")[1] }
  end

  def last_user_request
    @last_user_request ||= REDIS_CURRENT.get(last_user_request_key(message_user_id))
  end

  def create_user_poll(user_id:, poll:, type:)
    poll[:user_id] = user_id
    poll[:type] = type
    poll_id = poll["id"]
    REDIS_CURRENT.set("poll:#{poll_id}", poll)
  end

  def save_user_poll_answers(poll_id:, answer_numbers:)
    poll_key = "poll:#{poll_id}"
    poll = REDIS_CURRENT.get("poll:#{poll_id}")
    poll[:answers] = get_poll_answers(poll, answer_numbers)

  end

  def delete_user_poll # TODO: in the future if user wants to remove current filters or else

  end

  def get_poll_answers(poll, answer_numbers)
  end
end