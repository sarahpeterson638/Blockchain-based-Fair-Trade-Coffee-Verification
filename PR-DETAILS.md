Consumer Rewards System

Overview
Enhanced the Fair Trade Coffee Verification contract with a comprehensive Consumer Rewards System that incentivizes ethical coffee purchases through a tiered loyalty program. Consumers earn points based on coffee quality, certifications, and membership levels, promoting continued engagement with verified fair trade coffee.

Technical Implementation
• **New Data Maps**: Added 4 new maps for consumer profiles, purchases, batch records, and redemption levels
• **Membership Tiers**: Bronze (1x), Silver (2x), Gold (3x), and Platinum (5x) point multipliers
• **Smart Point Calculation**: Points based on quantity × 10 + quality bonus + certification bonus × membership multiplier
• **Purchase Tracking**: Prevents duplicate purchases and tracks consumer behavior
• **Redemption System**: Allows consumers to redeem earned points for rewards
• **14 New Functions**: 3 public functions and 11 read-only functions for complete functionality

Testing & Validation
✅ Contract passes clarinet check
✅ All npm tests successful  
✅ CI/CD pipeline configured
✅ Clarity v3 compliant with proper error handling