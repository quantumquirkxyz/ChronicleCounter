# Quantitative Market-Data Contract

This document defines the minimum versioned metadata required before a market or risk datum can enter a quantitative workflow.

## Canonical record

| Field | Type | Requirement |
|---|---|---|
| `schema_version` | string | Required; semantic schema version |
| `instrument_id` | string | Required; canonical instrument identity |
| `chain_id` | integer or null | Required for on-chain data |
| `venue_id` | string or null | Required when venue-specific |
| `quote_currency` | string | Required |
| `value` | integer/string decimal | Required; never an untyped float on the contract boundary |
| `value_scale` | integer | Required; explicit decimal scale |
| `unit` | string | Required; price, quantity, rate, volatility, or other declared unit |
| `event_time` | RFC 3339 timestamp | Required; source-event time |
| `ingest_time` | RFC 3339 timestamp | Required; collection time |
| `valid_until` | RFC 3339 timestamp or null | Required for expiring data |
| `source_id` | string | Required |
| `source_round` | string or null | Required for oracle-round sources |
| `confidence` | integer/string decimal or null | Required when the provider supplies uncertainty |
| `data_hash` | hex string | Required; canonical serialized-record hash |
| `provenance` | object | Required; source, transformation, and license metadata |

## Invariants

- `event_time <= ingest_time`.
- `valid_until` must be later than `event_time` when present.
- `value_scale` and `unit` must be interpreted together.
- A record with missing, zero, negative, or stale values is not automatically valid; consumers define instrument-specific policy.
- A schema change must increment `schema_version`; field meaning must never change silently.
- Canonical serialization must be deterministic across implementations.
- Every fixture and generated result must retain its `data_hash`.

## On-chain boundary

Solidity consumers must receive already-normalized integer values together with their scale and freshness metadata. They must not infer units from symbols or UI input.

A consumer should validate, as applicable:

1. source identity;
2. expected scale and quote currency;
3. timestamp freshness;
4. valid round or publication identifier;
5. positive/non-zero bounds;
6. confidence or deviation limits;
7. maximum permitted discontinuity;
8. fail-safe behavior when validation fails.

## Research manifest

Every backtest, differential test, or notebook result should record:

- Git commit;
- schema version;
- dataset hashes;
- source and license;
- transformation sequence;
- time window and timezone;
- train/validation/test boundaries;
- random seed;
- fees, gas, slippage, latency, funding, and capacity assumptions;
- reference-model version;
- tolerance policy;
- generated artifact hashes.

This contract is a reproducibility boundary, not a trading recommendation.
