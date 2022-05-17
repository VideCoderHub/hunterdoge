## Overview

HunterDoge is a decentralized social commenting platform built on the Binance Smart Chain (BSC). It empowers verified members to post comments, upvote/downvote, and moderate content in a transparent and secure way using smart contracts. The system ensures community-driven content moderation with vote-based rewards and reporting mechanisms to maintain high-quality discussions.

The frontend is a React-based web application integrated with Web3 libraries to connect user wallets and interact with the blockchain.

## Features

- Member Verification: Only verified members can post, vote, and moderate comments.

- Decentralized Comments: Comments are stored on-chain with timestamps and user metadata.

- Voting System: Users have limited votes to upvote or downvote comments.

- Reporting & Moderation: Comments can be reported; excessive reports hide inappropriate content.

- Edit Comments: Users can edit their own comments; edits reset their voting power.

- Admin Controls: Contract owner can moderate comments and adjust voting/report thresholds.

- Wallet Integration: Supports Binance Smart Chain wallets using bsc-use-wallet and Web3React.

- Google Sheets Integration: Backend sync with Google Sheets for data management and analytics.

- Responsive UI: Built with Material-UI, PancakeSwap UIKit, and styled-components for smooth UX.

## Technologies Used

- Frontend:
React, Material-UI, PancakeSwap UIKit, Styled-Components, React Router, Web3React, bsc-use-wallet

- Smart Contracts:
Solidity (0.8.7), Ownable, custom MemberStorage and comment voting contracts

- Blockchain:
Binance Smart Chain (BSC) mainnet integration

- Backend/Integrations:
Google Sheets API, Axios, Ethers.js

- Development & Build:
React Scripts, TypeScript, ESLint, gh-pages for deployment

## Getting Started
### Prerequisites

- Node.js (v14+)
- npm or yarn
- MetaMask or compatible BSC wallet

### Installation
    ```bash
    git clone https://github.com/codestreamhubio/hunterdoge.git
    cd hunterdoge
    npm install
    ```

### Running Locally

    ```bash
    npm start
    ```

Open http://localhost:3000 to view the app in the browser.

Building for Production
    ```bash
    npm run build
    ```

### Deployment

Uses gh-pages for deployment. Run:

    ```bash
    npm run deploy
    ```

#### Environment Variables

The project uses environment variables to connect external services:

    ```
    REACT_APP_SPREADSHEET_ID - Google Sheets ID for comments data
    REACT_APP_SHEET_ID - Sheet ID for member info
    REACT_APP_CLIENT_EMAIL - Google API client email
    REACT_APP_PRIVATE_KEY - Google API private key (ensure proper formatting)
    REACT_APP_BTQUERY - Binance query key or related API key
    ```

Make sure to configure these in your .env file.