# ClearanceCheck

A privacy-preserving smart contract on the Stacks blockchain that demonstrates an individual has no violent offenses or sex crime convictions without exposing their full criminal history.

## Overview

ClearanceCheck enables authorized verifiers to issue clearance certificates that cryptographically prove an individual is clear of specific offense types while maintaining the privacy of their complete criminal record. This solution is ideal for background checks, employment verification, and compliance scenarios where proving the absence of certain convictions is required.

## Features

- **Privacy-Preserving Verification**: Proves absence of violent offenses and sex crimes without revealing complete criminal history
- **Authorized Verifier System**: Only designated entities can issue clearance certificates
- **Time-Limited Certificates**: Clearances expire after approximately one year (52,560 blocks)
- **Certificate Lifecycle Management**: Support for issuance, renewal, and revocation
- **Verification History Tracking**: Maintains transparent count of verifications per individual
- **Expiry Status Monitoring**: Real-time checking of certificate validity and remaining time
- **Access Control**: Owner-only functions for managing authorized verifiers
- **Immutable Audit Trail**: On-chain record of all clearance activities

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest
- **Contract Name**: ClearanceCheck
- **Clearance Validity**: 52,560 blocks (approximately 1 year)

## Architecture

### Data Structures

**Authorized Verifiers Map**
```clarity
(define-map authorized-verifiers principal bool)
```
Tracks principals authorized to issue clearance certificates.

**Clearance Certificates Map**
```clarity
(define-map clearance-certificates
    principal
    {
        verified-by: principal,
        issue-height: uint,
        expiry-height: uint,
        is-clear: bool,
        revoked: bool
    }
)
```
Stores clearance certificate details for each subject.

**Verification Count Map**
```clarity
(define-map verification-count principal uint)
```
Maintains a count of verification events per subject for transparency.

### Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Unauthorized verifier attempted restricted operation
- `u102`: Subject already has verification (deprecated)
- `u103`: Certificate not found
- `u104`: Certificate expired
- `u105`: Certificate revoked

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) 2.0 or higher
- [Node.js](https://nodejs.org/) 16.x or higher
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ClearanceCheck
```

2. Navigate to the contract directory:
```bash
cd ClearanceCheck_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation:
```bash
clarinet --version
```

## Usage Examples

### Testing with Clarinet Console

Start the Clarinet console:
```bash
clarinet console
```

### Example 1: Add an Authorized Verifier

```clarity
;; Contract owner adds a new verifier
(contract-call? .ClearanceCheck add-verifier 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Example 2: Issue a Clearance Certificate

```clarity
;; Authorized verifier issues a clearance certificate
;; is-clear: true means NO violent offenses or sex crimes found
(contract-call? .ClearanceCheck issue-clearance 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5 true)
```

### Example 3: Check Clearance Validity

```clarity
;; Anyone can verify if a clearance is valid
(contract-call? .ClearanceCheck is-clearance-valid 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
```

### Example 4: Get Clearance Details

```clarity
;; Retrieve full certificate information
(contract-call? .ClearanceCheck get-clearance 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
```

### Example 5: Revoke a Clearance

```clarity
;; Original issuer or owner revokes a certificate
(contract-call? .ClearanceCheck revoke-clearance 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
```

### Example 6: Renew a Clearance

```clarity
;; Authorized verifier renews an existing clearance
(contract-call? .ClearanceCheck renew-clearance 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5 true)
```

### Example 7: Check Expiry Information

```clarity
;; Get expiry details including blocks remaining
(contract-call? .ClearanceCheck get-expiry-info 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
```

## Contract Functions Documentation

### Public Functions (State-Changing)

#### add-verifier
```clarity
(define-public (add-verifier (verifier principal)) (response bool uint))
```
Adds a new authorized verifier. Only callable by contract owner.

**Parameters:**
- `verifier`: Principal address to authorize

**Returns:** `(ok true)` on success, error code on failure

**Access:** Contract owner only

---

#### remove-verifier
```clarity
(define-public (remove-verifier (verifier principal)) (response bool uint))
```
Removes an authorized verifier. Only callable by contract owner.

**Parameters:**
- `verifier`: Principal address to remove

**Returns:** `(ok true)` on success, error code on failure

**Access:** Contract owner only

---

#### issue-clearance
```clarity
(define-public (issue-clearance (subject principal) (is-clear bool)) (response bool uint))
```
Issues a new clearance certificate for a subject. Certificate is valid for 52,560 blocks.

**Parameters:**
- `subject`: Principal address receiving the clearance
- `is-clear`: `true` if NO violent offenses or sex crimes found, `false` otherwise

**Returns:** `(ok true)` on success, error code on failure

**Access:** Authorized verifiers only

**Note:** Increments verification count and sets expiry to current height + 52,560 blocks

---

#### revoke-clearance
```clarity
(define-public (revoke-clearance (subject principal)) (response bool uint))
```
Revokes an existing clearance certificate.

**Parameters:**
- `subject`: Principal address whose clearance to revoke

**Returns:** `(ok true)` on success, error code on failure

**Access:** Original issuer or contract owner

---

#### renew-clearance
```clarity
(define-public (renew-clearance (subject principal) (is-clear bool)) (response bool uint))
```
Renews an existing clearance certificate with a new validity period.

**Parameters:**
- `subject`: Principal address whose clearance to renew
- `is-clear`: `true` if NO violent offenses or sex crimes found

**Returns:** `(ok true)` on success, error code on failure

**Access:** Authorized verifiers only

**Note:** Subject must have an existing certificate

---

### Read-Only Functions (Non-State-Changing)

#### is-authorized-verifier
```clarity
(define-read-only (is-authorized-verifier (verifier principal)) bool)
```
Checks if a principal is an authorized verifier.

**Parameters:**
- `verifier`: Principal address to check

**Returns:** `true` if authorized, `false` otherwise

---

#### get-clearance
```clarity
(define-read-only (get-clearance (subject principal)) (optional {...}))
```
Retrieves the complete clearance certificate for a subject.

**Parameters:**
- `subject`: Principal address to query

**Returns:** Optional containing certificate details or `none`

**Certificate Structure:**
```clarity
{
    verified-by: principal,
    issue-height: uint,
    expiry-height: uint,
    is-clear: bool,
    revoked: bool
}
```

---

#### is-clearance-valid
```clarity
(define-read-only (is-clearance-valid (subject principal)) bool)
```
Validates if a clearance is currently valid and active.

**Parameters:**
- `subject`: Principal address to check

**Returns:** `true` only if certificate exists, is-clear is true, not revoked, and not expired

**Validation Criteria:**
- Certificate exists
- `is-clear` is `true`
- Not revoked
- Current block height is before or at expiry height

---

#### has-clearance
```clarity
(define-read-only (has-clearance (subject principal)) bool)
```
Checks if a subject has any clearance certificate, regardless of validity.

**Parameters:**
- `subject`: Principal address to check

**Returns:** `true` if certificate exists, `false` otherwise

---

#### get-verification-count
```clarity
(define-read-only (get-verification-count (subject principal)) uint)
```
Retrieves the total number of verifications issued for a subject.

**Parameters:**
- `subject`: Principal address to query

**Returns:** Count of verifications (0 if none)

---

#### get-expiry-info
```clarity
(define-read-only (get-expiry-info (subject principal)) (response {...} uint))
```
Provides detailed expiry information for a clearance certificate.

**Parameters:**
- `subject`: Principal address to query

**Returns:** Response with expiry details or error code

**Response Structure:**
```clarity
{
    expiry-height: uint,
    is-expired: bool,
    blocks-remaining: uint
}
```

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet in development mode:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Ensure you have STX tokens on testnet

3. Deploy to testnet:
```bash
clarinet deploy --testnet
```

4. Verify deployment:
```bash
clarinet contract status ClearanceCheck --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Review and audit the contract thoroughly

3. Ensure sufficient STX for deployment fees

4. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

5. Verify deployment on explorer:
   - Visit https://explorer.stacks.co/
   - Search for your contract address

### Post-Deployment Steps

1. Add initial authorized verifiers:
```clarity
(contract-call? .ClearanceCheck add-verifier '<verifier-principal>)
```

2. Test core functionality with test subjects

3. Monitor contract activity and events

4. Document deployed contract address for integration

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to add/remove authorized verifiers and revoke any clearance
- **Authorized Verifiers**: Can issue, renew, and revoke their own clearances
- **Public Read Access**: Anyone can verify clearance validity without special permissions

### Best Practices

1. **Verifier Management**
   - Carefully vet organizations before authorizing as verifiers
   - Regularly audit the list of authorized verifiers
   - Remove compromised or untrusted verifiers immediately

2. **Certificate Issuance**
   - Verify subject identity before issuing clearances
   - Only set `is-clear` to `true` after thorough background checks
   - Document verification procedures off-chain

3. **Privacy Considerations**
   - Contract only reveals clearance status, not full criminal history
   - Verification count is public and may indicate checking frequency
   - Consider implications of public blockchain transparency

4. **Operational Security**
   - Protect contract owner private keys with hardware wallets
   - Use multi-signature wallets for high-value operations
   - Implement monitoring for unauthorized access attempts

5. **Certificate Management**
   - Monitor expiry dates and renew before expiration
   - Revoke certificates immediately if status changes
   - Maintain off-chain records for audit trails

### Known Limitations

- Certificates expire after 52,560 blocks and require manual renewal
- No automatic revocation mechanism if subject's status changes
- Verification count is publicly visible
- Certificate details are stored on public blockchain
- No built-in notification system for expiry or revocation

### Audit Recommendations

Before production deployment:
- Conduct professional smart contract audit
- Perform extensive testing with edge cases
- Verify access control mechanisms
- Test expiry and revocation workflows
- Review gas costs for all operations
- Validate error handling paths

## Development

### Running Tests

```bash
clarinet test
```

### Type Checking

```bash
clarinet check
```

### Code Analysis

```bash
clarinet analyze
```

### Console Testing

```bash
clarinet console
```

## Integration Guide

### For Third-Party Applications

1. **Connect to Stacks Blockchain**
```javascript
import { StacksMainnet } from '@stacks/network';
const network = new StacksMainnet();
```

2. **Call Contract Functions**
```javascript
import { callReadOnlyFunction, cvToJSON } from '@stacks/transactions';

const result = await callReadOnlyFunction({
  contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
  contractName: 'ClearanceCheck',
  functionName: 'is-clearance-valid',
  functionArgs: [principalCV('ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5')],
  network,
  senderAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
});
```

3. **Handle Responses**
```javascript
const isValid = cvToJSON(result).value;
console.log('Clearance valid:', isValid);
```

## Use Cases

- **Employment Screening**: Verify candidates have no disqualifying convictions
- **Volunteer Organizations**: Screen volunteers for safety-sensitive positions
- **Housing Applications**: Landlords verify tenant background without full disclosure
- **Licensing Authorities**: Issue professional licenses based on clearance status
- **Compliance Verification**: Meet regulatory requirements for background checks
- **Educational Institutions**: Screen staff and contractors

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with clear description

## License

See LICENSE file for details.

## Support

For questions and support:
- Open an issue on GitHub
- Review existing documentation
- Check Clarity language reference
- Consult Stacks blockchain documentation

## Resources

- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Stacks Blockchain Documentation](https://docs.stacks.co/)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [Stacks Explorer](https://explorer.stacks.co/)

## Version History

- **v1.0.0**: Initial release with core clearance verification functionality

---

Built with Clarity on Stacks Blockchain