# Talk to Your Database — AI Agent POC

A Ruby on Rails proof of concept demonstrating a conversational AI agent that lets you query a PostgreSQL database using plain English.

## How It Works

You ask a question in natural language. The agent uses **OpenAI function calling** to discover the database schema on demand and generate the right SQL query — no hardcoded schema.

```
User question
  → get_tables()            # discover available tables
  → get_table_schema(table) # inspect relevant columns
  → run_sql(query)          # execute a SELECT query
  → natural language answer + results
```

## Stack

- **Ruby on Rails 8.1** — web framework
- **PostgreSQL 16** — database
- **Bootstrap 5** — UI
- **OpenAI gpt-4o-mini** — text-to-SQL via function calling
- **Docker + Docker Compose** — zero local setup required

## Getting Started

**Prerequisites:** Docker and an OpenAI API key.

```bash
# Clone the repo
git clone https://github.com/ahmadelmalah/talk-to-your-database-ai-agent.git
cd talk-to-your-database-ai-agent

# Add your OpenAI API key
echo "OPENAI_API_KEY=your-key-here" > .env

# Start the app
docker compose up --build

# In another terminal — create DB, run migrations, seed data
docker compose exec web bin/rails db:create db:migrate db:seed
```

Visit **http://localhost:3000/orders**, click the chat bubble, and start asking questions.

## Example Questions

- "What's the latest order?"
- "How many orders are pending?"
- "Which customer spent the most money?"
- "Show me all cancelled orders over $500"
- "Who are the top 3 customers by revenue this month?"

## Project Structure

```
app/
  controllers/
    chat_controller.rb      # POST /chat endpoint
    orders_controller.rb    # orders listing
  services/
    sql_agent.rb            # OpenAI function calling agent loop
  views/
    orders/
      index.html.erb        # orders table
      _chat_sidebar.html.erb # chat UI (Bootstrap offcanvas)
```
