# ☕ Blockchain-based Fair Trade Coffee Verification

A comprehensive smart contract system built on Stacks blockchain for verifying and tracking fair trade coffee from farm to cup. This contract ensures transparency, authenticity, and ethical sourcing throughout the coffee supply chain.

## ✨ Features

- **📦 Coffee Batch Registration**: Farmers can register new coffee batches with detailed information
- **🔄 Supply Chain Tracking**: Track coffee through different stages (harvest, processing, shipping, etc.)
- **🏆 Quality Assessment**: Professional quality scoring system with multiple criteria
- **📜 Certification Management**: Handle fair trade and organic certifications
- **👥 Access Control**: Role-based permissions for handlers and certifiers
- **🔍 Batch Verification**: Verify authenticity and trace origin of any coffee batch
- **💰 Fair Trade Premium**: Track and verify fair trade premium payments

## 🚀 Quick Start

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm for testing

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Blockchain-based-Fair-Trade-Coffee-Verification

# Check contract syntax
clarinet check

# Run tests
npm install
npm test
```

## 📋 Contract Functions

### Public Functions

#### 🌱 `register-coffee-batch`
Register a new coffee batch from the farm.

```clarity
(register-coffee-batch 
  "FARM001"           ;; farm-id
  "Colombia, Huila"    ;; origin  
  "Caturra"           ;; variety
  u1640995200         ;; harvest-date (unix timestamp)
  "washed"            ;; processing-method
  u1000               ;; quantity-kg
  u150                ;; fair-trade-premium
)
```

#### 📊 `update-batch-stage`
Update the current stage of a coffee batch (requires authorized handler).

```clarity
(update-batch-stage
  u1                    ;; batch-id
  "processed"           ;; new-stage
  "Processing Plant A"  ;; location
  u25                   ;; temperature
  u65                   ;; humidity  
  "Quality processing completed"
)
```

#### 🏅 `assess-quality`
Assess the quality of a coffee batch with detailed scoring.

```clarity
(assess-quality
  u1              ;; batch-id
  u8              ;; aroma-score (1-10)
  u7              ;; acidity-score (1-10)
  u9              ;; body-score (1-10)
  u8              ;; flavor-score (1-10)
  "Excellent cup with bright acidity"
)
```

#### 📜 `add-certification`
Add a certification to a coffee batch (requires authorized certifier).

```clarity
(add-certification
  u1              ;; batch-id
  "Fair Trade"    ;; certification-type
  u1672531200     ;; expiry-date
)
```

### Read-Only Functions

#### 🔍 `get-batch-info`
Retrieve complete information about a coffee batch.

#### 📈 `verify-batch-authenticity` 
Verify the authenticity and get key details of a batch.

#### 💵 `get-fair-trade-premium`
Get the fair trade premium amount for a batch.

## 🏗️ Contract Architecture

### Data Maps

- **`coffee-batches`**: Main batch information storage
- **`batch-stages`**: Track each stage in the supply chain
- **`certifications`**: Store certification details
- **`quality-assessments`**: Professional quality evaluations
- **`authorized-handlers`**: Supply chain actors
- **`authorized-certifiers`**: Certification authorities

### Supply Chain Stages

1. **Harvested** 🌿 - Initial registration
2. **Processed** ⚙️ - Post-harvest processing  
3. **Dried** ☀️ - Drying stage
4. **Milled** 🏭 - Milling process
5. **Sorted** 📦 - Quality sorting
6. **Shipped** 🚢 - Export shipping
7. **Received** 📥 - Import receiving
8. **Roasted** 🔥 - Roasting process
9. **Packaged** 📦 - Final packaging
10. **Retail** 🏪 - Available for sale

## 🛡️ Security & Access Control

- **Contract Owner**: Can authorize/revoke handlers and certifiers
- **Authorized Handlers**: Can update batch stages and locations
- **Authorized Certifiers**: Can add certifications to batches
- **Farmers**: Can register batches and transfer ownership
- **Anyone**: Can read batch information and verify authenticity

## 🧪 Testing

The contract includes comprehensive tests covering:

- Batch registration and ownership
- Stage transitions and tracking  
- Quality assessment workflows
- Certification processes
- Access control mechanisms
- Error handling scenarios

```bash
npm test
```

## 🌍 Use Cases

### For Coffee Farmers 👨‍🌾
- Register coffee batches with origin details
- Track fair trade premium payments
- Transfer batch ownership through supply chain

### For Supply Chain Partners 🚛
- Update batch location and stage
- Record environmental conditions
- Maintain processing notes

### For Certifying Bodies 🏛️
- Issue fair trade and organic certifications
- Verify compliance with standards
- Track certification validity

### For Coffee Roasters ☕
- Verify batch authenticity and origin
- Access quality assessment scores
- Ensure ethical sourcing compliance

### For Consumers 🛒
- Trace coffee origin and journey
- Verify fair trade certifications
- Access quality and processing information

## 📊 Quality Scoring System

The contract uses a professional coffee cupping score system:

- **Aroma** (1-10): Fragrance and smell
- **Acidity** (1-10): Brightness and tartness
- **Body** (1-10): Mouthfeel and texture  
- **Flavor** (1-10): Taste characteristics
- **Overall Score**: Automatic average calculation

## 🤝 Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙋‍♀️ Support

For questions or support, please open an issue on GitHub or reach out to the development team.

---

*Empowering ethical coffee trade through blockchain transparency* 🌱☕🔗

