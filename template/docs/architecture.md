# Architecture

Written in the plan step. Keep it to what a new agent needs to work safely.

## Components
What the parts are, which repo each lives in, and what each owns.

## How they talk
Diagram (Mermaid) and the contract each connection uses. Details in `api-contract.md`.

```mermaid
flowchart LR
  A[Component] -->|contract| B[Component]
```

## Data
Main entities, where they are stored, who may write them.

## Running and shipping
How each part runs locally, how it is tested in CI, how it ships.
