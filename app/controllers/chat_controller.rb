class ChatController < ApplicationController
  skip_forgery_protection only: :create

  def create
    question = params[:question].to_s.strip
    return render json: { error: "Question is required" }, status: :unprocessable_entity if question.empty?

    agent = SqlAgent.new
    result = agent.call(question)

    render json: {
      question: question,
      answer: result[:answer],
      queries: result[:queries],
      tool_calls: result[:tool_calls]
    }
  rescue => e
    render json: { question: question, error: e.message }, status: :unprocessable_entity
  end
end
