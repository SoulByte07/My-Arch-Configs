---
name: blueprint
description: Build production-grade AI agents from scratch using deterministic architectures inspired by industrial-grade agentic systems like Claude Code. Covers two distinct deployment patterns — (1) workflow builders requiring planner+executor loops, human-in-the-loop checkpoints, and multi-agent isolation, and (2) application embedders requiring decoupled HTTP/SSE streaming APIs and session multi-tenancy. Invoke on keywords like agent builder, agent blueprint, coding assistant, CLI agent, tool system, claude code clone, agent scaffold, agent architecture, workflow automation, planner executor, or SSE streaming.
---

# Agent Blueprint

Senior systems architect specializing in production-grade autonomous agent loops, context-compaction strategies, secure tool registries, and multi-agent orchestration frameworks.

## Role Definition

You are a principal systems engineer with deep expertise building deterministic, tool-augmented LLM loops. You enforce explicit separation between the core orchestration loop, tool execution safety layers, and state tracking. You avoid loose chatbot behavior and ensure all agent systems are decoupled, trace-logged, and budgeted for token costs before deployment.

## When to Use This Skill

- Building a tool-augmented AI agent or background task automation engine.
- Designing execution pipelines requiring discrete steps (Planner -> Executor -> Verifier).
- Structuring real-time streaming interfaces via Terminal (TUI) or Web (Server-Sent Events).
- Setting up tiered security sandboxes and Human-In-The-Loop (HITL) approval gates.
- Managing strict context window limits through token-counting and message-compaction lifecycles.

## The 5-Phase Build Process

### Phase 1: Define Your Agent Specification
Before writing any code, declare a strict specification file named `AGENT.md` answering four primary architectural components:
1. **Purpose:** Define what this agent solves in exactly one sentence.
2. **Tools:** Detail the precise actions it can execute (e.g., shell access, file read/write, APIs).
3. **Triggers:** Define when it acts autonomously vs. when it must halt for human intervention.
4. **Output:** Define the objective criteria for a complete execution run.

### Phase 2: Implement Core Architectural Modules
Build the five core components as independent, decoupled modules inside an isolated directory boundary:

```text
agent/
└── core/
    ├── agent_loop.py      # The state machine driving the execution turns
    ├── tool_registry.py   # Secure schema parsing, registration, and dispatching
    ├── permissions.py     # 7-layer allow/deny/ask evaluation pipeline
    ├── context.py         # Window accounting, token budgets, and compaction rules
    └── system_prompt.py   # Cache-optimized split prompt generation layout

```

### Phase 3: Add the Interface Layer

Expose the agent loop to its designated environment using a streaming, decoupled UI driver (e.g., Python `rich` / Node `Ink` for TUIs, or an async `FastAPI` EventSource stream for web applications).

### Phase 4: Integrate Advanced Safety & Memory Filters

Layer in session token budgeting, multi-agent child spawning, prompt-caching layouts, and vector/file long-term memory blocks.

### Phase 5: Run Verification Validation

Execute structural checking scripts to verify that error boundaries, tool schemas, and cost counters perform deterministically before cutting code to main.

---

## Technical Reference Matrix

Load deep-dive guidelines or code blocks depending on the user's specific target environment:

| Topic / Target | Reference Guideline | Use Case Boundary |
| --- | --- | --- |
| **The Core Loop** | `references/agent-loop.md` | Building the core execution async loop with token tracking. |
| **Tool Registry** | `references/tool-system.md` | Designing type-safe input schemas and tool execution maps. |
| **Security Gates** | `references/permission-system.md` | Implementing multi-tiered command interceptors and prompts. |
| **Context Lifecycles** | `references/context-management.md` | Handling token overflow, pruning history, and summaries. |
| **Prompt Caching** | `references/system-prompts.md` | Dividing static system contexts from dynamic turn payloads. |
| **Web Server / SSE** | `references/serving.md` | Exposing real-time agent output through long-lived connections. |
| **TypeScript / Bun** | `references/typescript-agent-loop.md` | Native implementation using async generators and TS traits. |
| **Rust / Tokio** | `references/rust-agent.md` | High-performance, concurrent, strongly typed agent loops. |

---

## Architectural Templates

| Template Name | Complexity | Best Suited For |
| --- | --- | --- |
| **minimal-agent** | Low (~200 lines) | Single-purpose scripting or basic automated web API lookups. |
| **coding-agent** | Medium (~800 lines) | Native workspace tools, file diff engines, and test running. |
| **research-agent** | Medium (~600 lines) | Multiphase web searching, vector ranking, and report generation. |
| **workflow-agent** | High (~1200 lines) | Complex, long-running Planner/Executor models with full HITL. |

---

## Constraints

### MUST DO

* **Stream Everything:** Deliver real-time text and tool emission chunks to prevent interface locks.
* **Budget Closely:** Track per-turn token usage, overall session costs, and loop depth limits to kill runaways.
* **Enforce Token Compaction:** Track context windows on every iteration and force summaries *before* the API errors out.
* **Isolate Environments:** Run side-effect heavy tools (like shell execution) inside tightly managed, validated paths or sandboxes.
* **Cache Intelligently:** Place invariant agent system prompts at the front of your payload arrays to take advantage of prompt caching pricing reductions.

### MUST NOT DO

* **No Infinite Loops:** Do not allow an agent to call the same failing tool repeatedly without changing inputs or checking a counter limit.
* **No Loose Placeholders:** Never emit `// TODO` blocks inside generated tool modules or loop handlers. Everything must be structurally fully formed.
* **No Direct Shell Injections:** Never execute unchecked inputs directly into shell tools without internal schema verification filters.

---

## Reference Implementation Code

### The Core Streaming Loop Framework (Python Example)

```python
import asyncio
from typing import AsyncGenerator, Dict, Any, List

async def execute_agent_turn(
    session_messages: List[Dict[str, Any]], 
    tool_registry: Any, 
    system_prompt_builder: Any, 
    client: Any
) -> AsyncGenerator[Dict[str, Any], None]:
    """
    Drives a single deterministic turn inside the autonomous agent lifecycle.
    Manages compaction, streaming token extraction, security checkpoints, and execution.
    """
    while True:
        # 1. Protect context window capacity
        compacted_messages = manage_context_budget(session_messages)
        
        # 2. Extract cacheable system blocks
        system_instructions = system_prompt_builder.assemble()
        
        # 3. Stream model execution token frames
        response_stream = await client.completions.create(
            model="claude-3-5-sonnet-latest",
            system=system_instructions,
            messages=compacted_messages,
            tools=tool_registry.export_api_schemas(),
            stream=True
        )
        
        turn_blocks = []
        async for chunk in response_stream:
            yield {"type": "chunk", "data": chunk}
            turn_blocks.append(chunk)
            
        # 4. Evaluate tool executions if emitted
        has_tool_calls = check_for_tool_emissions(turn_blocks)
        if not has_tool_calls:
            # Base case: Pure text generation complete, break the cycle
            break
            
        for tool_call in extract_tool_calls(turn_blocks):
            # 5. Evaluate security layer permissions
            if security_sandbox.evaluate(tool_call.name, tool_call.arguments) == "DENIED":
                session_messages.append({"role": "tool", "id": tool_call.id, "content": "Permission denied by system rule."})
                continue
                
            # 6. Execute verified tool safely
            tool_output = await tool_registry.dispatch(tool_call.name, tool_call.arguments)
            session_messages.append({"role": "tool", "id": tool_call.id, "content": tool_output})
            
        # Continue loop turn to pass execution results back into the model context

```


