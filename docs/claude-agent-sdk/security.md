# Security

Secure deployment patterns for production agents.

## Threat Model

Agents can be manipulated via:
- Malicious user input (prompt injection)
- Compromised data sources (indirect injection)
- Overly permissive tool access

## Defense in Depth

Layer multiple security controls:

```
┌─────────────────────────────────────┐
│         Network Controls            │  ← Allowlist, proxy
├─────────────────────────────────────┤
│         Container Isolation         │  ← Sandboxed runtime
├─────────────────────────────────────┤
│         Filesystem Controls         │  ← Mount restrictions
├─────────────────────────────────────┤
│         Permission System           │  ← Tool restrictions
├─────────────────────────────────────┤
│         Hooks (Validation)          │  ← Input/output checks
└─────────────────────────────────────┘
```

## Isolation Technologies

| Technology | Isolation | Performance | Complexity |
|------------|-----------|-------------|------------|
| Sandbox runtime | Good | Very low | Low |
| Containers (Docker) | Setup dependent | Low | Medium |
| gVisor | Excellent | Medium/High | Medium |
| VMs (Firecracker) | Excellent | High | Medium/High |

## Container Hardening

### Basic Docker Setup

```dockerfile
FROM node:20-slim

# Non-root user
RUN useradd -m agent
USER agent

WORKDIR /workspace
COPY --chown=agent:agent . .

# Read-only filesystem where possible
```

### Run with Restrictions

```bash
docker run \
  --read-only \
  --cap-drop=ALL \
  --security-opt=no-new-privileges \
  --network=none \
  --memory=1g \
  --cpus=1 \
  -v /workspace:/workspace \
  agent-image
```

### Key Restrictions

| Flag | Purpose |
|------|---------|
| `--read-only` | Immutable filesystem |
| `--cap-drop=ALL` | No Linux capabilities |
| `--no-new-privileges` | Prevent privilege escalation |
| `--network=none` | No network access |
| `--memory=1g` | Memory limit |
| `--cpus=1` | CPU limit |

## Filesystem Controls

### Mount Only Needed Directories

```bash
# Good - explicit workspace
-v /project/workspace:/workspace

# Bad - mounting home
-v $HOME:/home/agent  # Exposes .ssh, .aws, etc
```

### Never Mount

- `~/.ssh` - SSH keys
- `~/.aws` - AWS credentials
- `~/.config` - App configs with secrets
- `.env` files - Environment secrets
- `/etc` - System configs

### Read-Only Mounts

```bash
# Config that agent should read but not modify
-v /project/config:/config:ro
```

## Network Controls

### Proxy Pattern

Route all traffic through a proxy with allowlists:

```
Agent → Proxy → Internet
         ↓
    Allowlist check
    Credential injection
    Request logging
```

### Implementation

```typescript
const options = {
  httpProxy: 'http://proxy:8080',
  // Proxy handles:
  // - Domain allowlist
  // - Credential injection (API keys)
  // - Request/response logging
};
```

### Allowlist Domains

```
# proxy-allowlist.txt
api.github.com
registry.npmjs.org
pypi.org
```

## Credential Management

### Never Expose to Agent

```diff
- // Bad: Credentials in prompt
- const prompt = `Use API key: sk-xxx to call the API`;

+ // Good: Proxy injects credentials
+ // Agent makes request → Proxy adds auth header → API
```

### Proxy Credential Injection

```typescript
// Proxy configuration
{
  rules: [
    {
      match: 'api.github.com/*',
      headers: {
        'Authorization': `Bearer ${process.env.GITHUB_TOKEN}`
      }
    }
  ]
}
```

## Hook-Based Security

### Block Dangerous Commands

```typescript
{
  event: 'PreToolUse',
  matcher: 'Bash',
  handler: async (ctx) => {
    const blocked = [
      'rm -rf /',
      'sudo',
      'chmod 777',
      '> /dev',
      'curl | sh',
      'wget | bash'
    ];

    const command = ctx.input.command.toLowerCase();
    const match = blocked.find(p => command.includes(p));

    if (match) {
      await alertSecurity({ command, pattern: match });
      return {
        hookSpecificOutput: {
          permissionDecision: 'deny',
          message: `Blocked: ${match}`
        }
      };
    }
    return { hookSpecificOutput: { permissionDecision: 'allow' } };
  }
}
```

### Validate File Paths

```typescript
{
  event: 'PreToolUse',
  matcher: 'Write',
  handler: async (ctx) => {
    const { path } = ctx.input;

    // Must be in workspace
    if (!path.startsWith('/workspace/')) {
      return {
        hookSpecificOutput: {
          permissionDecision: 'deny',
          message: 'Can only write to /workspace/'
        }
      };
    }

    // No path traversal
    if (path.includes('..')) {
      return {
        hookSpecificOutput: {
          permissionDecision: 'deny',
          message: 'Path traversal not allowed'
        }
      };
    }

    return { hookSpecificOutput: { permissionDecision: 'allow' } };
  }
}
```

### Detect Secrets in Output

```typescript
{
  event: 'PreToolUse',
  matcher: 'Write',
  handler: async (ctx) => {
    const secretPatterns = [
      /api[_-]?key\s*[:=]\s*['"][^'"]+['"]/i,
      /password\s*[:=]\s*['"][^'"]+['"]/i,
      /secret\s*[:=]\s*['"][^'"]+['"]/i,
      /-----BEGIN (RSA |EC )?PRIVATE KEY-----/,
    ];

    const content = ctx.input.content;
    const hasSecret = secretPatterns.some(p => p.test(content));

    if (hasSecret) {
      return {
        hookSpecificOutput: {
          permissionDecision: 'deny',
          message: 'Content appears to contain secrets'
        }
      };
    }
    return { hookSpecificOutput: { permissionDecision: 'allow' } };
  }
}
```

## Audit Logging

Log all agent actions:

```typescript
{
  event: 'PostToolUse',
  handler: async (ctx) => {
    await auditLog({
      timestamp: Date.now(),
      sessionId: ctx.sessionId,
      tool: ctx.toolName,
      input: sanitize(ctx.input),  // Remove sensitive data
      output: truncate(ctx.output, 1000),
      success: !ctx.error
    });
    return {};
  }
}
```

## Production Checklist

- [ ] Container runs as non-root
- [ ] All capabilities dropped
- [ ] Read-only filesystem where possible
- [ ] Network restricted or proxied
- [ ] No sensitive directories mounted
- [ ] Credentials injected via proxy, not exposed
- [ ] Dangerous commands blocked via hooks
- [ ] File paths validated
- [ ] Secret detection enabled
- [ ] All actions audit logged
- [ ] `maxTurns` set to prevent runaway
- [ ] Resource limits configured (memory, CPU)
