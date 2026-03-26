class ChatController < ApplicationController
  skip_forgery_protection only: :create

  def create
    question = params[:question].to_s.strip
    return render json: { error: "Question is required" }, status: :unprocessable_entity if question.empty?

    agent = SqlAgent.new
    sql = agent.generate_sql(question)
    result = ActiveRecord::Base.connection.exec_query(sql)

    render json: {
      question: question,
      sql: sql,
      columns: result.columns,
      rows: result.rows
    }
  rescue => e
    render json: { question: question, error: e.message }, status: :unprocessable_entity
  end
end
