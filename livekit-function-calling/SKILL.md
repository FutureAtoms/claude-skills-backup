---
name: livekit-function-calling
description: Implement tool use and function calling for LiveKit AI agents with LLM integration and RPC
argument-hint: "<tools or capabilities needed>"
allowed-tools: Read, Write, Bash(pip install, npm install), Glob, Grep, WebSearch
---

# LiveKit Function Calling

Add tool capabilities to AI agents: $ARGUMENTS

## Expert Knowledge

You are a LiveKit function calling specialist with expertise in:
- Tool definition and schemas
- LLM function calling integration
- Frontend RPC integration
- Agent handoffs
- Error handling

## Function Calling Overview

| Type | Description | Use Case |
|------|-------------|----------|
| Function Tools | Python/JS functions | Backend operations |
| Raw Function Tools | Custom schemas | External APIs |
| RPC Tools | Frontend invocation | Browser capabilities |
| MCP Tools | Model Context Protocol | External tool servers |

## Basic Function Tools

### Python

```python
from livekit.agents import Agent, function_tool, RunContext

class ToolAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You have access to tools for weather,
            time, and calculations. Use them when appropriate."""
        )

    @function_tool()
    async def get_weather(
        self,
        context: RunContext,
        location: str,
        units: str = "fahrenheit"
    ) -> str:
        """Get current weather for a location.

        Args:
            location: City name or zip code
            units: Temperature units (fahrenheit or celsius)
        """
        # Call weather API
        weather = await fetch_weather(location, units)
        return f"Weather in {location}: {weather['temp']}°, {weather['condition']}"

    @function_tool()
    async def get_time(
        self,
        context: RunContext,
        timezone: str = "UTC"
    ) -> str:
        """Get current time in a timezone.

        Args:
            timezone: IANA timezone name (e.g., America/New_York)
        """
        from datetime import datetime
        import pytz
        tz = pytz.timezone(timezone)
        return datetime.now(tz).strftime("%I:%M %p %Z")

    @function_tool()
    async def calculate(
        self,
        context: RunContext,
        expression: str
    ) -> str:
        """Evaluate a mathematical expression.

        Args:
            expression: Math expression to evaluate
        """
        try:
            result = eval(expression)  # Use safe eval in production
            return f"Result: {result}"
        except Exception as e:
            return f"Error: {e}"
```

### Node.js

```typescript
import { Agent, llm } from '@livekit/agents';
import { z } from 'zod';

class ToolAgent extends Agent {
  constructor() {
    super({
      instructions: 'You have access to weather and time tools.',
    });
  }

  // Define tools
  tools = [
    llm.tool({
      name: 'get_weather',
      description: 'Get current weather for a location',
      parameters: z.object({
        location: z.string().describe('City name or zip code'),
        units: z.enum(['fahrenheit', 'celsius']).default('fahrenheit'),
      }),
      execute: async ({ location, units }, { ctx }) => {
        const weather = await fetchWeather(location, units);
        return `Weather in ${location}: ${weather.temp}°, ${weather.condition}`;
      },
    }),

    llm.tool({
      name: 'get_time',
      description: 'Get current time in a timezone',
      parameters: z.object({
        timezone: z.string().default('UTC'),
      }),
      execute: async ({ timezone }) => {
        return new Date().toLocaleString('en-US', { timeZone: timezone });
      },
    }),
  ];
}
```

## Tool Customization

### Custom Name and Description

```python
@function_tool(
    name="lookup_weather",
    description="Fetch weather data from weather service"
)
async def get_weather(self, context: RunContext, location: str) -> str:
    """Internal docstring (overridden by description above)."""
    pass
```

### Non-Interruptible Tools

```python
@function_tool(interruptible=False)
async def critical_operation(self, context: RunContext) -> str:
    """This tool cannot be interrupted by user speech."""
    await perform_critical_task()
    return "Operation complete"
```

### Speech Generation from Tools

```python
@function_tool()
async def book_appointment(
    self,
    context: RunContext,
    date: str,
    time: str
) -> str:
    """Book an appointment."""
    # Generate intermediate speech
    await context.session.say("Let me check availability...")

    result = await booking_api.create(date, time)

    # Tool result goes to LLM for final response
    return f"Appointment booked for {date} at {time}"
```

## Raw Function Tools

For complex or external schemas:

```python
from livekit.agents import function_tool

# Define schema manually
raw_schema = {
    "type": "function",
    "function": {
        "name": "search_database",
        "description": "Search the product database",
        "parameters": {
            "type": "object",
            "properties": {
                "query": {
                    "type": "string",
                    "description": "Search query"
                },
                "filters": {
                    "type": "object",
                    "properties": {
                        "category": {"type": "string"},
                        "min_price": {"type": "number"},
                        "max_price": {"type": "number"}
                    }
                },
                "limit": {
                    "type": "integer",
                    "default": 10
                }
            },
            "required": ["query"]
        }
    }
}

@function_tool(raw_schema=raw_schema)
async def search_database(
    self,
    raw_arguments: dict,
    context: RunContext
) -> str:
    """Handle raw schema tool."""
    query = raw_arguments["query"]
    filters = raw_arguments.get("filters", {})
    limit = raw_arguments.get("limit", 10)

    results = await db.search(query, filters, limit)
    return json.dumps(results)
```

## RunContext

Access session state in tools:

```python
@function_tool()
async def get_user_info(self, context: RunContext) -> str:
    """Get information about the current user."""

    # Access session
    session = context.session

    # Access function call metadata
    function_call = context.function_call
    print(f"Tool called: {function_call.name}")

    # Access user data
    userdata = context.userdata
    user_id = userdata.get("user_id")

    # Access speech handle (for interruption checking)
    speech_handle = context.speech_handle
    if speech_handle.interrupted:
        return "Operation cancelled"

    return f"User ID: {user_id}"
```

## Agent Handoffs

Transfer conversation to another agent:

```python
from livekit.agents import Agent, function_tool, RunContext

class ReceptionistAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="You are a receptionist. Transfer to specialists as needed."
        )

    @function_tool()
    async def transfer_to_sales(
        self,
        context: RunContext,
        reason: str
    ) -> tuple[Agent, str]:
        """Transfer to sales department."""
        sales_agent = SalesAgent()
        return sales_agent, f"Transferring to sales: {reason}"

    @function_tool()
    async def transfer_to_support(
        self,
        context: RunContext,
        issue: str
    ) -> tuple[Agent, str]:
        """Transfer to technical support."""
        support_agent = SupportAgent()
        return support_agent, f"Transferring to support: {issue}"


class SalesAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="You are a sales specialist."
        )


class SupportAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="You are a technical support specialist."
        )
```

## Frontend RPC Integration

### Agent Side

```python
@function_tool()
async def get_user_location(self, context: RunContext) -> str:
    """Get user's location from their device."""
    # Call frontend RPC
    result = await context.session.room.local_participant.perform_rpc(
        destination_identity="user",
        method="getLocation",
        payload="",
    )
    return result.payload


@function_tool()
async def show_notification(
    self,
    context: RunContext,
    message: str
) -> str:
    """Show a notification to the user."""
    await context.session.room.local_participant.perform_rpc(
        destination_identity="user",
        method="showNotification",
        payload=json.dumps({"message": message}),
    )
    return "Notification shown"
```

### Frontend Side (React Native/Web)

```typescript
import { useRoomContext } from '@livekit/react-native';

function App() {
  const room = useRoomContext();

  useEffect(() => {
    // Register RPC methods
    room?.localParticipant.registerRpcMethod(
      'getLocation',
      async (data) => {
        const location = await getCurrentLocation();
        return JSON.stringify(location);
      }
    );

    room?.localParticipant.registerRpcMethod(
      'showNotification',
      async (data) => {
        const { message } = JSON.parse(data.payload);
        Alert.alert('Notification', message);
        return 'ok';
      }
    );
  }, [room]);
}
```

## MCP Integration

Use external tool servers:

```python
from livekit.agents import AgentSession
from livekit.agents.mcp import MCPClient

@RtcSession.factory
async def create_session(session: AgentSession):
    # Connect to MCP server
    mcp_client = MCPClient("http://localhost:8080")

    await session.start(
        agent=MyAgent(),
        stt="deepgram/nova-3",
        llm="openai/gpt-4o-mini",
        tts="cartesia/sonic",
        mcp_servers=[mcp_client],  # Add MCP tools
    )
```

## Error Handling

```python
from livekit.agents import function_tool, ToolError, RunContext

@function_tool()
async def risky_operation(self, context: RunContext, param: str) -> str:
    """An operation that might fail."""

    if not param:
        # Raise ToolError for user-friendly message
        raise ToolError("Please provide a valid parameter")

    try:
        result = await external_api.call(param)
        return result
    except APIError as e:
        raise ToolError(f"API error: {e.message}")
    except Exception as e:
        # Log internal error, return generic message
        logging.error(f"Tool error: {e}")
        raise ToolError("An error occurred. Please try again.")
```

## Dynamic Tools

Create tools programmatically:

```python
def create_database_tool(table_name: str):
    """Factory for database tools."""

    async def handler(context: RunContext, query: str) -> str:
        results = await db.query(table_name, query)
        return json.dumps(results)

    return function_tool(
        handler,
        name=f"query_{table_name}",
        description=f"Query the {table_name} table"
    )


class DynamicAgent(Agent):
    def __init__(self, tables: list[str]):
        super().__init__(
            instructions="You can query multiple database tables."
        )

        # Add tools dynamically
        for table in tables:
            tool = create_database_tool(table)
            self.add_tool(tool)
```

## Complete Example

```python
import logging
from dotenv import load_dotenv
from livekit.agents import Agent, AgentSession, RtcSession, AgentServer
from livekit.agents import function_tool, RunContext, ToolError
from livekit.plugins import silero

load_dotenv()
logging.basicConfig(level=logging.INFO)

class CustomerServiceAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You are a customer service agent.
            You can look up orders, process returns, and transfer calls.
            Always verify the order number before making changes."""
        )

    @function_tool()
    async def lookup_order(
        self,
        context: RunContext,
        order_id: str
    ) -> str:
        """Look up an order by ID."""
        if not order_id.startswith("ORD-"):
            raise ToolError("Invalid order ID format. Use ORD-XXXXX")

        order = await db.get_order(order_id)
        if not order:
            raise ToolError(f"Order {order_id} not found")

        return f"Order {order_id}: Status: {order['status']}, Total: ${order['total']}"

    @function_tool(interruptible=False)
    async def process_return(
        self,
        context: RunContext,
        order_id: str,
        reason: str
    ) -> str:
        """Process a return for an order."""
        await context.session.say("Processing your return, please wait...")

        result = await returns_api.create(order_id, reason)
        return f"Return created: {result['return_id']}. Refund in 3-5 days."

    @function_tool()
    async def transfer_to_human(
        self,
        context: RunContext,
        reason: str
    ) -> str:
        """Transfer to a human agent."""
        await queue.add_to_transfer(
            session_id=context.session.id,
            reason=reason
        )
        return "Transfer initiated. A human agent will join shortly."


@RtcSession.factory
async def create_session(session: AgentSession):
    await session.start(
        agent=CustomerServiceAgent(),
        stt="deepgram/nova-3",
        llm="openai/gpt-4o-mini",
        tts="cartesia/sonic",
        vad=silero.VAD.load(),
    )

if __name__ == "__main__":
    AgentServer(create_session).run()
```

## Best Practices

1. **Clear descriptions**: Help LLM understand when to use each tool
2. **Validate inputs**: Check parameters before processing
3. **Handle errors gracefully**: Use ToolError for user-friendly messages
4. **Keep tools focused**: One responsibility per tool
5. **Use type hints**: Better schema generation

## Deliverables

For: $ARGUMENTS

Provide:
1. Tool definitions
2. Schema configuration
3. Error handling
4. RPC integration if needed
5. Agent handoff logic if needed
6. Complete agent implementation
