# 🔒 WattShare - P2P Escrow Smart Contract

> A secure peer-to-peer escrow system built on Stacks blockchain using Clarity smart contracts

## ✨ Overview

WattShare is a trustless escrow contract that holds STX tokens until both parties agree to release funds, or until an arbitration timeout occurs. Perfect for learning finite state machines and timeout logic in blockchain development!

## 🎯 Features

- 🤝 **Peer-to-Peer Escrow**: Secure transactions between buyers and sellers
- 💰 **STX Token Support**: Native Stacks token escrow
- ⚖️ **Optional Arbitration**: Third-party dispute resolution
- ⏰ **Timeout Protection**: Automatic refund after timeout period
- 🔄 **State Machine**: Clean finite state transitions
- 🛡️ **Security First**: Built-in authorization and validation

## 📊 Escrow States

| State | Value | Description |
|-------|-------|-------------|
| CREATED | 0 | Escrow initialized, awaiting funding |
| FUNDED | 1 | Buyer has deposited STX |
| DISPUTED | 2 | Dispute raised, awaiting arbitration |
| COMPLETED | 3 | Funds released to seller |
| REFUNDED | 4 | Funds returned to buyer |

## 🚀 Quick Start

### Create an Escrow

```clarity
(contract-call? .wattshare create-escrow 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; seller
  u1000000                                      ;; amount (1 STX)
  u144                                          ;; timeout (144 blocks ≈ 1 day)
  (some 'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE) ;; optional arbiter
)
```

### Fund the Escrow

```clarity
(contract-call? .wattshare fund-escrow u0)
```

### Release Funds to Seller

```clarity
(contract-call? .wattshare release-to-seller u0)
```

### Mutual Release (Either Party)

```clarity
(contract-call? .wattshare mutual-release u0)
```

### Raise a Dispute

```clarity
(contract-call? .wattshare raise-dispute u0)
```

### Arbiter Resolves Dispute

```clarity
(contract-call? .wattshare arbitrate-release 
  u0      ;; escrow-id
  true    ;; release to seller (false = refund to buyer)
)
```

### Timeout Refund

```clarity
(contract-call? .wattshare timeout-refund u0)
```

## 🔍 Read-Only Functions

### Get Escrow Details

```clarity
(contract-call? .wattshare get-escrow u0)
```

### Check Escrow State

```clarity
(contract-call? .wattshare get-escrow-state u0)
```

### Check if Timeout Refund Available

```clarity
(contract-call? .wattshare can-timeout-refund u0)
```

### Get Current Escrow ID Counter

```clarity
(contract-call? .wattshare get-escrow-nonce)
```

## 🔐 Security Model

- ✅ **Buyer Authorization**: Only buyer can fund and release
- ✅ **Mutual Release**: Both parties can trigger mutual release
- ✅ **Arbiter Control**: Only designated arbiter can resolve disputes
- ✅ **Timeout Protection**: Automatic refund after deadline
- ✅ **State Validation**: Strict state machine enforcement

## 📝 Use Cases

- 🛒 **E-commerce**: Secure online purchases
- 💼 **Freelance Work**: Pay-on-delivery contracts
- 🏠 **Real Estate**: Deposit protection
- 🎨 **NFT Sales**: Trustless digital asset trading
- 🤝 **Service Agreements**: Milestone-based payments

## ⚠️ Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | `err-not-found` | Escrow ID does not exist |
| u101 | `err-unauthorized` | Caller not authorized |
| u102 | `err-invalid-state` | Invalid state transition |
| u103 | `err-insufficient-amount` | Amount must be greater than 0 |
| u104 | `err-timeout-not-reached` | Timeout period not elapsed |
| u105 | `err-invalid-party` | Buyer and seller must be different |
| u106 | `err-no-arbiter` | No arbiter assigned to escrow |

## 🧪 Testing

```bash
clarinet test
```

## 🛠️ Development

### Prerequisites

- Clarinet CLI
- Stacks blockchain knowledge
- Basic understanding of Clarity

### Local Development

```bash
clarinet check
clarinet console
```

## 📚 What You'll Learn

- ✨ **Finite State Machines**: Clean state management patterns
- ⏱️ **Timeout Logic**: Block-height based time constraints
- 🔒 **Escrow Patterns**: Trustless fund holding
- 🎯 **Authorization**: Multi-party access control
- 💎 **Clarity Best Practices**: Production-ready smart contracts

## 🤝 Contributing

Contributions welcome! This is an MVP designed for learning and experimentation.

## 📄 License

MIT License - feel free to use for learning and building!

## 🌟 Acknowledgments

Built with ❤️ for the Stacks ecosystem and blockchain learners everywhere!

---

**Happy Building! 🚀**