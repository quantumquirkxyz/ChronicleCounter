# Asynchronous execution protocol

- Status: Proposed
- Phase: 4
- Related ADR: ADR-0004

## Request model

```solidity
struct ExecutionRequest {
    bytes32 requestId;
    uint256 instanceId;
    bytes32 definitionId;
    uint64 definitionVersion;
    bytes32 transitionId;
    uint64 nonce;
    uint64 expiresAt;
    bytes32 inputHash;
    bytes32 verificationPolicy;
    bool consumed;
}
```

The request identifier is derived from the instance, definition version, transition, nonce, and engine domain separator. It must be unique within the engine.

## Confirmation model

```solidity
struct ExecutionConfirmation {
    bytes32 requestId;
    bytes32 resultHash;
    bytes proof;
}
```

The engine validates:

1. Request exists and is not consumed.
2. Request has not expired.
3. Definition and extension identity still match the request.
4. Proof satisfies the configured verification policy.
5. Result hash matches the accepted result encoding.
6. The confirmation caller is authorized by policy.

On success, the engine marks the request consumed and applies the result atomically.

## Required events

```solidity
event ExecutionRequested(
    bytes32 indexed requestId,
    uint256 indexed instanceId,
    bytes32 indexed transitionId,
    uint64 nonce,
    uint64 expiresAt,
    bytes32 inputHash
);

event ExecutionConfirmed(
    bytes32 indexed requestId,
    uint256 indexed instanceId,
    bytes32 indexed resultHash,
    address confirmer
);

event ExecutionRejected(
    bytes32 indexed requestId,
    uint256 indexed instanceId,
    bytes32 reasonHash
);
```

## Required errors

- `RequestNotFound(bytes32 requestId)`
- `RequestAlreadyConsumed(bytes32 requestId)`
- `RequestExpired(bytes32 requestId)`
- `InvalidConfirmation(bytes32 requestId)`
- `UnauthorizedConfirmer(address confirmer)`
- `DefinitionVersionMismatch(bytes32 requestId)`

## Security invariants

- A request can be consumed at most once.
- A request cannot be confirmed for another instance.
- Expired requests cannot mutate canonical state.
- A worker or indexer cannot bypass the engine through an off-chain write.
- Confirmation handling is idempotent at the canonical state layer.
