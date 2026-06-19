# 🏗 Scaffold-ETH 2 - Challenge 4: DEX

This is the repository for **Challenge 4: Decentralized Exchange (DEX)** from [Speedrun Ethereum](https://speedrunethereum.com/).

## Overview

In this challenge, we build a simple decentralized exchange (DEX) using the constant product formula (`x * y = k`). The DEX allows users to:
- Swap ETH for a custom ERC-20 token (Balloons - `$BAL`) and vice versa.
- Add liquidity to the pool to earn fees.
- Remove liquidity from the pool.

The goal is to understand AMM (Automated Market Maker) mechanics, liquidity pools, pricing curves, swap fees, and LP token math. 

## Features
- **Constant Product AMM**: Built using the `x * y = k` pricing model.
- **Liquidity Provisioning**: Earn a 0.3% fee on trades by providing liquidity.
- **Scaffold-ETH 2**: Built on a modern Web3 stack including Next.js, RainbowKit, Hardhat, and Wagmi.

## Quick Start

1. Install dependencies:
   ```bash
   yarn install
   ```
2. Start the local network in the first terminal:
   ```bash
   yarn chain
   ```
3. Deploy the contracts in a second terminal:
   ```bash
   yarn deploy
   ```
4. Start the frontend in a third terminal:
   ```bash
   yarn start
   ```

Navigate to `http://localhost:3000` to interact with your DEX!