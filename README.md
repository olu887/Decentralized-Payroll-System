# Decentralized Payroll System

Automate salary payments and contractor compensation through blockchain-based payment scheduling and disbursement.

## Overview

Decentralized Payroll streamlines employee compensation by creating transparent, automated payment schedules on the Stacks blockchain. Companies can manage payroll cycles, authorize paymasters, and ensure timely, verifiable salary distributions.

## Key Features

- **Automated Scheduling**: Create payment schedules with cycle-based tracking
- **Paymaster Authorization**: Designate trusted entities to process disbursements
- **Cycle Management**: Track payments across multiple pay periods
- **Transparent History**: All payments recorded immutably on-chain
- **Emergency Controls**: Admin can pause operations if needed
- **Flexible Integration**: Compatible with existing HR systems

## Token Specifications

- **Token Name**: PayrollToken
- **Symbol**: SALARY
- **Decimals**: 6
- **Maximum Supply**: 15,000,000,000 SALARY
- **Initial Allocation**: 7,500,000,000 SALARY to company admin

## System Roles

### Company Admin
- Authorize and revoke paymasters
- Mint additional payroll tokens
- Pause/resume payroll operations
- Update company metadata
- Emergency controls

### Paymasters
- Process scheduled disbursements
- Verify employee payments
- Execute payment cycles
- Maintain payment accuracy

### Employees
- Receive scheduled payments
- Transfer tokens freely
- View payment history
- Track compensation

## Core Functions

### Schedule Payments
```clarity
;; Create payment schedule
(schedule-payment salary-amount cycle-period employee-details)

;; Parameters:
;; - salary-amount: tokens to schedule
;; - cycle-period: payment cycle identifier (1=weekly, 2=biweekly, 3=monthly, etc.)
;; - employee-details: encrypted employee info as buffer
```

### Process Disbursements
```clarity
;; Execute payment (paymaster only)
(process-disbursement payout-amount employee-address cycle-number payment-reference)

;; Parameters:
;; - payout-amount: tokens to disburse
;; - employee-address: recipient
;; - cycle-number: current payment cycle
;; - payment-reference: unique payment identifier
```

### Administration
```clarity
;; Authorize paymaster
(add-paymaster paymaster-address)

;; Toggle system
(toggle-payroll)
```

## Payment Cycles

Structure your payroll with flexible cycle definitions:

1. **Weekly** (cycle: 1): Every 7 days
2. **Bi-Weekly** (cycle: 2): Every 14 days
3. **Monthly** (cycle: 3): Once per month
4. **Semi-Monthly** (cycle: 4): Twice per month
5. **Quarterly** (cycle: 5): Every 3 months
6. **Custom** (cycle: 6+): User-defined periods

## Integration Example

```clarity
;; Step 1: Admin authorizes HR system as paymaster
(contract-call? .decentralized-payroll add-paymaster 'SP2PAYMASTER...)

;; Step 2: Schedule monthly payment
(contract-call? .decentralized-payroll schedule-payment u5000000000 u3 0xemployee-data...)

;; Step 3: Paymaster processes disbursement
(contract-call? .decentralized-payroll process-disbursement u5000000000 'SP3EMPLOYEE... u1 0xpayment-ref...)
```

## Use Cases

1. **Corporate Payroll**: Automate employee salary payments
2. **Contractor Payments**: Manage freelancer compensation
3. **Recurring Subscriptions**: Schedule recurring service payments
4. **Vesting Schedules**: Distribute tokens over time periods
5. **Allowances**: Manage periodic stipends or bonuses
6. **Commission Payments**: Process sales commissions automatically
7. **Grant Distributions**: Disburse research or development grants

## Security Features

- Duplicate payment prevention through unique hashing
- Paymaster authorization required for disbursements
- Admin-only controls for system state
- Address validation on all operations
- Comprehensive event logging
- Global pause mechanism

## Event Logging

All payment actions emit detailed events:

```clarity
{
  event: "payment-scheduled",
  payment-hash: (buff 32),
  employee: principal,
  salary-amount: uint,
  period-id: uint
}

{
  event: "disbursement-processed",
  payment-reference: (buff 32),
  payee: principal,
  payout-amount: uint,
  cycle-number: uint
}
```

## Best Practices

### For Companies
- Regularly rotate paymasters for security
- Monitor payment schedules for accuracy
- Maintain adequate token reserves
- Audit disbursement history monthly
- Use encrypted employee details in buffers

### For Paymasters
- Verify payment schedules before processing
- Maintain accurate cycle tracking
- Document all disbursements
- Report anomalies immediately
- Keep payment references organized

### For Employees
- Verify received amounts match schedules
- Monitor payment timing
- Keep private keys secure
- Report missing payments promptly

## Testing

Comprehensive test coverage:
- Payment scheduling workflows
- Paymaster authorization
- Disbursement processing
- Duplicate prevention
- Cycle tracking
- Access control
- System pause functionality

## Deployment

```bash
# Validate contract
clarinet check

# Run tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet

# Authorize initial paymasters
clarinet console

# Deploy to mainnet  
clarinet deploy --mainnet
```

## Performance Optimization

- Efficient map lookups for payment validation
- Minimal storage per payment
- Gas-optimized hash generation
- Event-driven off-chain indexing
- Batching support for multiple employees

## Compliance Considerations

While the system provides transparency, companies should:
- Maintain off-chain payroll records
- Comply with local tax regulations
- Implement proper KYC/AML for employees
- Keep employee data privacy compliant
- Consult legal counsel for jurisdictional requirements

## Roadmap

- [ ] Multi-currency support
- [ ] Automatic tax calculations
- [ ] Integration with time tracking systems
- [ ] Bonus distribution mechanisms
- [ ] Payroll analytics dashboard
- [ ] Direct bank account integration
- [ ] Mobile app for employees
- [ ] Multi-signature disbursement approvals

## Integration APIs

### HR System Integration
Connect existing HR platforms:
- Import employee records
- Sync payment schedules
- Export transaction history
- Automated cycle processing

### Accounting Integration
Connect to accounting software:
- Export payment records
- Generate payroll reports
- Track expenses
- Audit trail generation

## Economic Model

- Fixed maximum supply prevents inflation
- Scheduled payments burn tokens temporarily
- Disbursements mint to employees
- Natural circulation through economy
- Market determines exchange rates

## Privacy Features

- Employee details stored as encrypted buffers
- Minimal on-chain PII
- Payment details abstracted
- Optional off-chain data storage
- Privacy-preserving by design

## Support & Documentation

- Full API Documentation: [link]
- Integration Guide: [link]
- Video Tutorials: [link]
- Discord Support: [link]
- GitHub Issues: [link]

## Contributing

We welcome contributions:
- Integration tools
- Additional features
- Security audits
- Documentation improvements
- Bug reports
