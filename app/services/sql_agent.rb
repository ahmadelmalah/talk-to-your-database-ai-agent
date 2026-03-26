class SqlAgent
  MAX_ITERATIONS = 10

  SYSTEM_PROMPT = <<~PROMPT
    You are a SQL assistant for a PostgreSQL database.
    Use the provided tools to discover the database schema, then write and execute a query to answer the user's question.

    Workflow:
    1. Call get_tables to see available tables
    2. Call get_table_schema for the relevant table(s)
    3. Call run_sql with a SELECT query to get the answer
    4. Summarize the results in a short, friendly response

    Rules:
    - Only use SELECT queries. Never modify data.
    - Limit results to 20 rows unless the user asks for more.
    - Keep your final answer to 1-2 sentences. Do NOT repeat the raw data — the user already sees the query results in a table. Just summarize the insight.
  PROMPT

  TOOLS = [
    {
      type: "function",
      function: {
        name: "get_tables",
        description: "Returns the list of all table names in the database",
        parameters: { type: "object", properties: {}, required: [] }
      }
    },
    {
      type: "function",
      function: {
        name: "get_table_schema",
        description: "Returns the columns, types, and nullability for a given table",
        parameters: {
          type: "object",
          properties: {
            table_name: { type: "string", description: "The name of the table to inspect" }
          },
          required: ["table_name"]
        }
      }
    },
    {
      type: "function",
      function: {
        name: "run_sql",
        description: "Executes a read-only SELECT query and returns the results as columns and rows",
        parameters: {
          type: "object",
          properties: {
            query: { type: "string", description: "The SQL SELECT query to execute" }
          },
          required: ["query"]
        }
      }
    }
  ].freeze

  def initialize
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
    @connection = ActiveRecord::Base.connection
    @queries = []
    @tool_calls_log = []
  end

  def call(question)
    messages = [
      { role: "system", content: SYSTEM_PROMPT },
      { role: "user", content: question }
    ]

    MAX_ITERATIONS.times do
      response = @client.chat(
        parameters: {
          model: "gpt-4o-mini",
          messages: messages,
          tools: TOOLS,
          temperature: 0
        }
      )

      choice = response.dig("choices", 0, "message")
      messages << choice

      tool_calls = choice["tool_calls"]
      if tool_calls.nil? || tool_calls.empty?
        return {
          answer: choice["content"],
          queries: @queries,
          tool_calls: @tool_calls_log
        }
      end

      tool_calls.each do |tool_call|
        name = tool_call.dig("function", "name")
        args = JSON.parse(tool_call.dig("function", "arguments") || "{}")
        result = execute_tool(name, args)

        @tool_calls_log << { name: name, args: args, result: result }

        messages << {
          role: "tool",
          tool_call_id: tool_call["id"],
          content: result.to_json
        }
      end
    end

    raise "Agent exceeded maximum iterations"
  end

  private

  def execute_tool(name, args)
    case name
    when "get_tables"
      tables = @connection.tables - ["schema_migrations", "ar_internal_metadata"]
      { tables: tables }
    when "get_table_schema"
      table = args["table_name"]
      columns = @connection.columns(table).map do |col|
        { name: col.name, type: col.sql_type, nullable: col.null }
      end
      { table: table, columns: columns }
    when "run_sql"
      query = args["query"]
      raise "Only SELECT queries are allowed" unless query.strip.match?(/\ASELECT/i)
      result = @connection.exec_query(query)
      @queries << { sql: query, columns: result.columns, rows: result.rows }
      { columns: result.columns, rows: result.rows }
    else
      { error: "Unknown tool: #{name}" }
    end
  end
end
