# Chronicle Threat Model

## Assets

- Definition identity and immutable version bindings.
- Instance state and transition history.
- Authorization policy decisions.
- Extension integrity and code-hash metadata.
- Cross-instance isolation.
- Reproducible execution traces.

## Trust boundaries

1. User to on-chain core: untrusted input; structural and resource validation required.
2. Core to extension: constrained call surface; exact registered reference required.
3. Off-chain worker to core: untrusted report; explicit verification policy required.
4. Indexer to read API: derived data only; rebuild from events.
5. Administrator to registry: privileged but least-privilege and event-audited.

## Primary threats and controls

| Threat | Control |
| --- | --- |
| Malformed definition | bounded structural validation and deterministic rejection |
| Version substitution | exact address/version/code-hash binding |
| Unauthorized transition | explicit policy check at the canonical seam |
| Cross-instance mutation | instance-keyed storage and invariant tests |
| Stale external result | freshness and verification policy before acceptance |
| Resource exhaustion | explicit limits on states, transitions, extensions, and payload sizes |
| Off-chain authority drift | workers can submit requests only; contracts validate canonical effects |
| Admin abuse | least privilege, events, and documented operational controls |

## Security posture

The MVP must not claim production readiness or economic safety. Independent review is required before handling real value.
