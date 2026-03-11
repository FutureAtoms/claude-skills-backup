---
name: livekit-telephony
description: Integrate LiveKit with telephony via SIP/PSTN for inbound and outbound voice calls with AI agents
argument-hint: "<telephony requirements>"
allowed-tools: Read, Write, Bash(lk, pip install), Glob, Grep, WebSearch
---

# LiveKit Telephony Integration

Build phone-connected AI agents: $ARGUMENTS

## Expert Knowledge

You are a LiveKit telephony specialist with expertise in:
- SIP trunk configuration
- Inbound and outbound call handling
- PSTN integration
- DTMF and call transfers
- Phone number provisioning

## Telephony Overview

| Feature | Description |
|---------|-------------|
| SIP | Session Initiation Protocol for VoIP |
| PSTN | Public Switched Telephone Network |
| DID | Direct Inward Dialing (phone numbers) |
| DTMF | Touch-tone input (dial pad) |
| Trunks | Bridge between SIP provider and LiveKit |

## LiveKit Phone Numbers

### Provision Numbers via CLI

```bash
# List available numbers
lk phone list-available --country US --area-code 415

# Purchase a number
lk phone purchase --number +14155551234

# List owned numbers
lk phone list

# Release a number
lk phone release --number +14155551234
```

### Supported Regions

- US Local Numbers
- US Toll-Free (800, 888, etc.)
- More regions coming

## SIP Trunk Configuration

### Inbound Trunk

Route incoming calls to LiveKit:

```bash
# Create inbound trunk
lk sip trunk create-inbound \
  --name "my-inbound-trunk" \
  --numbers "+14155551234" \
  --allowed-addresses "0.0.0.0/0"  # Or restrict to SIP provider IPs
```

### Outbound Trunk

Enable outgoing calls:

```bash
# Create outbound trunk
lk sip trunk create-outbound \
  --name "my-outbound-trunk" \
  --address "sip.twilio.com" \
  --username "your-username" \
  --password "your-password" \
  --numbers "+14155551234"
```

### Via API (Python)

```python
from livekit.api import LiveKitAPI
from livekit.protocol import sip as sip_proto

api = LiveKitAPI()

# Create inbound trunk
inbound = await api.sip.create_sip_inbound_trunk(
    sip_proto.CreateSIPInboundTrunkRequest(
        trunk=sip_proto.SIPInboundTrunkInfo(
            name="inbound-trunk",
            numbers=["+14155551234"],
            allowed_addresses=["0.0.0.0/0"],
        )
    )
)

# Create outbound trunk
outbound = await api.sip.create_sip_outbound_trunk(
    sip_proto.CreateSIPOutboundTrunkRequest(
        trunk=sip_proto.SIPOutboundTrunkInfo(
            name="outbound-trunk",
            address="sip.twilio.com",
            numbers=["+14155551234"],
            auth_username="username",
            auth_password="password",
        )
    )
)
```

## Dispatch Rules

Route calls to rooms:

```bash
# Route all calls to a shared room
lk sip dispatch-rule create \
  --name "default-rule" \
  --trunk-ids "trunk-id" \
  --room-name "support-room"

# Route to individual rooms per caller
lk sip dispatch-rule create \
  --name "individual-rule" \
  --trunk-ids "trunk-id" \
  --room-prefix "call-"  # Creates call-{caller-id}
```

### Via API

```python
# Create dispatch rule
rule = await api.sip.create_sip_dispatch_rule(
    sip_proto.CreateSIPDispatchRuleRequest(
        rule=sip_proto.SIPDispatchRuleInfo(
            name="ai-agent-rule",
            trunk_ids=["trunk-id"],
            rule=sip_proto.SIPDispatchRule(
                dispatch_rule_individual=sip_proto.SIPDispatchRuleIndividual(
                    room_prefix="call-",
                    pin="",  # Optional PIN
                )
            ),
            attributes={"department": "support"},
        )
    )
)
```

## Agent Configuration

### Telephony-Optimized Agent

```python
from livekit.agents import Agent, AgentSession, RtcSession, AgentServer
from livekit.plugins import silero, noise_cancellation

class PhoneAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You are a phone support agent.
            - Speak clearly and slightly slower
            - Confirm important information
            - Handle poor audio quality gracefully"""
        )

    async def on_enter(self):
        # Check if this is a phone call
        for p in self.session.room.remote_participants.values():
            if p.kind == "SIP":
                await self.session.say(
                    "Thank you for calling. How can I help you today?"
                )

@RtcSession.factory
async def create_session(session: AgentSession):
    await session.start(
        agent=PhoneAgent(),
        stt="deepgram/nova-3-phonecall",  # Optimized for phone audio
        llm="openai/gpt-4o-mini",
        tts="cartesia/sonic",
        vad=silero.VAD.load(),
        noise_cancellation=noise_cancellation.NC(),  # Phone-optimized
    )
```

## Making Outbound Calls

```python
from livekit.api import LiveKitAPI
from livekit.protocol import sip as sip_proto

async def make_call(phone_number: str, room_name: str):
    api = LiveKitAPI()

    # Create SIP participant (makes the call)
    participant = await api.sip.create_sip_participant(
        sip_proto.CreateSIPParticipantRequest(
            sip_trunk_id="outbound-trunk-id",
            sip_call_to=phone_number,
            room_name=room_name,
            participant_identity=f"caller-{phone_number}",
            participant_name="AI Agent",
            play_ringtone=True,
        )
    )

    return participant

# Usage
participant = await make_call("+14155559999", "outbound-call-room")
```

## DTMF Handling

Handle touch-tone input:

```python
from livekit.agents import function_tool, RunContext

class DTMFAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You handle phone menu navigation.
            Ask users to press numbers for options."""
        )

    async def on_enter(self):
        await self.session.say(
            "Press 1 for sales, 2 for support, or 0 for an operator."
        )

    async def on_dtmf(self, digits: str):
        """Handle DTMF input."""
        if digits == "1":
            await self.transfer_to_sales()
        elif digits == "2":
            await self.transfer_to_support()
        elif digits == "0":
            await self.transfer_to_human()
        else:
            await self.session.say("Invalid option. Please try again.")

    @function_tool()
    async def send_dtmf(
        self,
        context: RunContext,
        digits: str
    ) -> str:
        """Send DTMF tones to the caller."""
        await context.session.send_dtmf(digits)
        return f"Sent DTMF: {digits}"
```

## Call Transfer

### Blind Transfer

```python
@function_tool()
async def blind_transfer(
    self,
    context: RunContext,
    phone_number: str
) -> str:
    """Transfer call to another number."""
    await context.session.say("Transferring your call now.")

    # SIP REFER for blind transfer
    await context.session.transfer(phone_number)
    return "Call transferred"
```

### Warm Transfer

```python
@function_tool()
async def warm_transfer(
    self,
    context: RunContext,
    phone_number: str,
    context_message: str
) -> str:
    """Warm transfer with context."""
    await context.session.say("Please hold while I connect you.")

    # Call the target number
    target = await make_call(phone_number, context.session.room.name)

    # Brief the target
    await context.session.say(
        f"Connecting caller who needs help with: {context_message}",
        to_participant=target.identity
    )

    # Conference the original caller
    await context.session.unhold()
    return "Warm transfer complete"
```

## Third-Party SIP Providers

### Twilio Configuration

```bash
# Get Twilio SIP credentials from console.twilio.com

lk sip trunk create-outbound \
  --name "twilio-outbound" \
  --address "your-domain.pstn.twilio.com" \
  --username "twilio-username" \
  --password "twilio-password" \
  --numbers "+1..."
```

### Telnyx Configuration

```bash
lk sip trunk create-outbound \
  --name "telnyx-outbound" \
  --address "sip.telnyx.com" \
  --username "your-username" \
  --password "your-password" \
  --numbers "+1..."
```

### Plivo Configuration

```bash
lk sip trunk create-outbound \
  --name "plivo-outbound" \
  --address "phone.plivo.com" \
  --username "auth-id" \
  --password "auth-token" \
  --numbers "+1..."
```

## HD Voice and Codecs

```python
# Configure for best quality
await api.sip.create_sip_inbound_trunk(
    sip_proto.CreateSIPInboundTrunkRequest(
        trunk=sip_proto.SIPInboundTrunkInfo(
            name="hd-trunk",
            numbers=["+1..."],
            # Enable HD codecs
            headers={
                "X-Codec-Priority": "opus,g722,pcmu"
            }
        )
    )
)
```

## Region Pinning

For compliance and latency:

```python
# Pin to specific region
await api.sip.create_sip_inbound_trunk(
    sip_proto.CreateSIPInboundTrunkRequest(
        trunk=sip_proto.SIPInboundTrunkInfo(
            name="eu-trunk",
            numbers=["+44..."],
            # Pin to EU region
            region="eu-west-1",
        )
    )
)
```

## Complete Example

```python
import logging
from dotenv import load_dotenv
from livekit.agents import Agent, AgentSession, RtcSession, AgentServer
from livekit.agents import function_tool, RunContext
from livekit.plugins import silero, noise_cancellation
from livekit.api import LiveKitAPI
from livekit.protocol import sip as sip_proto

load_dotenv()
logging.basicConfig(level=logging.INFO)

class PhoneSupportAgent(Agent):
    def __init__(self):
        super().__init__(
            instructions="""You are a phone support agent.
            - Speak clearly at a moderate pace
            - Confirm spelling of names and numbers
            - Offer to transfer to a human if needed"""
        )

    async def on_enter(self):
        await self.session.say(
            "Thank you for calling customer support. "
            "How may I assist you today?"
        )

    async def on_dtmf(self, digits: str):
        logging.info(f"DTMF received: {digits}")
        await self.session.say(f"You pressed {digits}")

    @function_tool()
    async def lookup_account(
        self,
        context: RunContext,
        phone_number: str
    ) -> str:
        """Look up account by phone number."""
        account = await db.get_account_by_phone(phone_number)
        if account:
            return f"Account found: {account['name']}, ID: {account['id']}"
        return "No account found for this phone number"

    @function_tool()
    async def transfer_to_human(
        self,
        context: RunContext,
        reason: str
    ) -> str:
        """Transfer to human agent."""
        await context.session.say(
            "I'll connect you with a human agent. Please hold."
        )
        # Add to queue or transfer
        return "Transfer initiated"


@RtcSession.factory
async def create_session(session: AgentSession):
    await session.start(
        agent=PhoneSupportAgent(),
        stt="deepgram/nova-3-phonecall",
        llm="openai/gpt-4o-mini",
        tts="cartesia/sonic",
        vad=silero.VAD.load(),
        noise_cancellation=noise_cancellation.NC(),
    )

if __name__ == "__main__":
    AgentServer(create_session).run()
```

## Best Practices

1. **Use phone-optimized models**: Nova-3-phonecall for STT
2. **Enable noise cancellation**: Essential for phone audio
3. **Speak clearly**: Slower, clearer for phone quality
4. **Handle DTMF**: Support touch-tone navigation
5. **Test with real phones**: Simulator != real phone

## Deliverables

For: $ARGUMENTS

Provide:
1. SIP trunk configuration
2. Phone number provisioning
3. Dispatch rules
4. Agent optimization for phone
5. DTMF handling
6. Transfer logic
