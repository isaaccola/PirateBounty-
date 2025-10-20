#  Pirate's Bounty Treasure Raid

An adventurous smart contract system for maritime raids and treasure distribution on the Stacks blockchain.

## Overview

The Pirate's Bounty Treasure Raid is a swashbuckling platform where pirates buy shares to join treasure raids, and through the spin of fortune's wheel, one first mate claims the captain's treasure chest. Captain Blackbeard commands all maritime operations.

## Features

- **Harbor Operations**: Launch and abandon treasure raids
- **Share System**: Pirates can buy multiple shares (up to configurable limit)
- **Mate Selection**: Fortune's wheel determines the lucky first mate
- **Treasure Distribution**: First mate claims the plundered booty
- **Captain's Cut**: 5% tribute to Captain Blackbeard
- **Doubloon Refunds**: Failed raids allow pirates to reclaim their gold

## Key Functions

### For Captain Blackbeard

- `launch-raid`: Initialize a new treasure raid voyage
- `choose-first-mate`: Spin fortune's wheel to select the first mate
- `collect-captains-share`: Claim captain's cut after treasure distribution
- `abandon-voyage`: Cancel raid if minimum crew not assembled

### For Pirates

- `buy-shares`: Purchase shares to join the raid
- `claim-treasure-chest`: First mate claims the treasure
- `process-pirate-refund`: Recover doubloons if voyage is cancelled

### Read-Only Functions

- `get-boarding-fee`: Current cost per share
- `get-voyage-status`: Complete raid information
- `get-pirate-shares`: Check pirate's share count
- `get-first-mate`: View the chosen first mate (post-selection)
- `get-chest-status`: Check if treasure chest has been opened

## Configuration Parameters

- **Boarding Fee**: STX cost per share
- **Voyage Duration**: Blocks until raid conclusion
- **Minimum Crew**: Required pirates for valid raid
- **Maximum Shares**: Per-pirate share limit
- **Captain's Cut Rate**: Fixed at 5%

## Security Features

- Only Captain can manage harbor operations
- Time-locked mate selection
- Single treasure claim per raid
- Protected refund mechanism
- Minimum crew requirements

## Use Cases

- Pirate-themed community events
- Maritime adventure gamification
- Transparent prize distribution
- Crew/guild treasury management

## Technical Details

- Written in Clarity for Stacks blockchain
- Deterministic fortune wheel algorithm
- Gas-efficient operations
- No external dependencies
- Fully transparent maritime logic

## Installation

Deploy to Stacks blockchain using Clarinet or your preferred deployment tool.

