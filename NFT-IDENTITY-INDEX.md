# NFT Identity Index

`nft-identity-index.json` links each backed-up NFT to two different kinds of immutable identifiers:

1. **On-chain identity and mint evidence**
   - EIP-155 chain ID
   - token standard (`erc721` or `erc1155`)
   - contract address
   - token ID
   - mint transaction hash
   - block number and block hash
   - transaction index and log index
   - mint event type, recipient and quantity

2. **Content recovery references**
   - metadata and media Arweave transaction IDs
   - expected root CIDs
   - CAR SHA-256 digests and sizes

The canonical NFT identity is the chain, contract address and token ID together. A mint transaction hash is a direct evidence link, but it is not sufficient by itself because one transaction can mint multiple NFTs. The `mint.log_index` field gives the zero-based position of the event across the entire block. The receipt-local position counts only logs within the transaction. For ERC-1155 batches, `batch_index` selects the item within the event.

The [17 December 2026 reconciliation](https://github.com/thechurchofagi/trinity-accord/blob/428d0ae399d6011478fcfb19def477a37375ecdd/audit/chronicle-logs/README.md) verified all 175 positions against ordered block receipts. Use this identity index or the [machine-readable crosswalk](https://github.com/thechurchofagi/trinity-accord/blob/428d0ae399d6011478fcfb19def477a37375ecdd/audit/chronicle-logs/resolution.json) for event lookup. The older timestamp export retains 173 historical log numbers that point to other transactions.

## Storage boundary

This repository stores the structured identity index because it is small, reviewable and useful for direct lookup. Large CAR and media payloads remain in Arweave and GitHub Releases. The identity index does not duplicate binary NFT content.

## Regeneration

To reproduce the historical generator, use a disposable checkout. The generator writes an identity index. Keep the committed evidence intact. Set `ETH_RPC_URL` to an Ethereum-compatible JSON-RPC endpoint and run:

```bash
node scripts/generate_nft_identity_index.mjs
python3 scripts/test_nft_identity_index_contract.py
```

The generator scans zero-address ERC-721 and ERC-1155 transfer logs, selects the earliest mint event for every token in `token_index.json`, and re-verifies the selected event against its transaction receipt. It fails closed if any NFT cannot be resolved or any receipt does not contain the expected mint log.

The optional high-160-bit address and low-96-bit serial decomposition is only an informational interpretation of packed token IDs. It is not used as the canonical identity or as evidence of authorship.
