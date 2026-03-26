class SqlAgent
  SCHEMA = <<~SQL
    Table: orders
    Columns:
      id (bigint, primary key)
      customer_name (varchar)
      product (varchar)
      quantity (integer)
      unit_price (numeric)
      status (varchar) — values: pending, confirmed, shipped, delivered, cancelled
      ordered_at (timestamp)
      created_at (timestamp)
      updated_at (timestamp)
  SQL

  SYSTEM_PROMPT = <<~PROMPT
    You are a SQL assistant. Given a natural language question about an orders database, generate a PostgreSQL SELECT query to answer it.

    #{SCHEMA}

    Rules:
    - Only output the SQL query, nothing else. No explanation, no markdown.
    - Only SELECT queries. Never INSERT, UPDATE, DELETE, DROP, ALTER, or any DDL/DML.
    - Always query the "orders" table.
    - Limit results to 20 rows unless the user asks for more.
  PROMPT

  def initialize
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def generate_sql(question)
    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: [
          { role: "system", content: SYSTEM_PROMPT },
          { role: "user", content: question }
        ],
        temperature: 0
      }
    )

    sql = response.dig("choices", 0, "message", "content").strip
    sql = sql.gsub(/\A```sql\s*/i, "").gsub(/```\s*\z/, "").strip

    raise "Only SELECT queries are allowed" unless sql.match?(/\ASELECT/i)

    sql
  end
end
