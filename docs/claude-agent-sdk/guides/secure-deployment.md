# Securely deploying AI agents

A guide to securing Claude Code and Agent SDK deployments with isolation, credential management, and network controls

---

Claude Code and the Agent SDK are powerful tools that can execute code, access files, and interact with external services on your behalf. Like any tool with these capabilities, deploying them thoughtfully ensures you get the benefits while maintaining appropriate controls.

## What are we protecting against?

Agents can take unintended actions due to prompt injection (instructions embedded in content they process) or model error. Claude models are designed to resist this. Defense in depth is still good practice though. For example, if an agent processes a malicious file that instructs it to send customer data to an external server, network controls can block that request entirely.

## Built-in security features

Claude Code includes several security features that address common concerns:

- **Permissions system**: Every tool and bash command can be configured to allow, block, or prompt the user for approval. Use glob patterns to create rules like "allow all npm commands" or "block any command with sudo".
- **Static analysis**: Before executing bash commands, Claude Code runs static analysis to identify potentially risky operations.
- **Web search summarization**: Search results are summarized rather than passing raw content directly into the context, reducing the risk of prompt injection.
- **Sandbox mode**: Bash commands can run in a sandboxed environment that restricts filesystem and network access.

## Security principles

### Security boundaries

A security boundary separates components with different trust levels. For high-security deployments, you can place sensitive resources (like credentials) outside the boundary containing the agent.

### Least privilege

When needed, you can restrict the agent to only the capabilities required for its specific task:

| Resource | Restriction options |
|----------|---------------------|
| Filesystem | Mount only needed directories, prefer read-only |
| Network | Restrict to specific endpoints via proxy |
| Credentials | Inject via proxy rather than exposing directly |
| System capabilities | Drop Linux capabilities in containers |

### Defense in depth

For high-security environments, layering multiple controls provides additional protection:

- Container isolation
- Network restrictions
- Filesystem controls
- Request validation at a proxy

## Isolation technologies

| Technology | Isolation strength | Performance overhead | Complexity |
|------------|-------------------|---------------------|------------|
| Sandbox runtime | Good (secure defaults) | Very low | Low |
| Containers (Docker) | Setup dependent | Low | Medium |
| gVisor | Excellent (with correct setup) | Medium/High | Medium |
| VMs (Firecracker, QEMU) | Excellent (with correct setup) | High | Medium/High |

### Sandbox runtime

For lightweight isolation without containers, sandbox-runtime enforces filesystem and network restrictions at the OS level.

### Containers

Containers provide isolation through Linux namespaces. A security-hardened container configuration includes:

- `--cap-drop ALL` - Removes Linux capabilities
- `--security-opt no-new-privileges` - Prevents privilege escalation
- `--read-only` - Makes container's root filesystem immutable
- `--network none` - Removes all network interfaces
- `--memory 2g` - Limits memory usage
- `--pids-limit 100` - Limits process count

### gVisor

gVisor intercepts system calls in userspace before they reach the host kernel, implementing its own compatibility layer that handles most syscalls without involving the real kernel.

### Virtual machines

VMs provide hardware-level isolation through CPU virtualization extensions. Firecracker is designed for lightweight microVM isolation—it can boot VMs in under 125ms with less than 5 MiB memory overhead.

## Credential management

### The proxy pattern

The recommended approach is to run a proxy outside the agent's security boundary that injects credentials into outgoing requests. The agent sends requests without credentials, the proxy adds them, and forwards the request to its destination.

### Configuring Claude Code to use a proxy

**Option 1: ANTHROPIC_BASE_URL**

```bash
export ANTHROPIC_BASE_URL="http://localhost:8080"
```

**Option 2: HTTP_PROXY / HTTPS_PROXY**

```bash
export HTTP_PROXY="http://localhost:8080"
export HTTPS_PROXY="http://localhost:8080"
```

## Filesystem configuration

### Read-only code mounting

When the agent needs to analyze code but not modify it:

```bash
docker run -v /path/to/code:/workspace:ro agent-image
```

**Warning**: Even read-only access to a code directory can expose credentials. Common files to exclude or sanitize:

| File | Risk |
|------|------|
| `.env`, `.env.local` | API keys, database passwords, secrets |
| `~/.git-credentials` | Git passwords/tokens in plaintext |
| `~/.aws/credentials` | AWS access keys |
| `*.pem`, `*.key` | Private keys |

### Writable locations

For ephemeral workspaces in containers, use `tmpfs` mounts that exist only in memory and are cleared when the container stops:

```bash
docker run \
  --read-only \
  --tmpfs /tmp:rw,noexec,nosuid,size=100m \
  --tmpfs /workspace:rw,noexec,size=500m \
  agent-image
```
