;; Decentralized Payroll System
;; Automate salary payments and contractor compensation

(define-trait payroll-trait
  (
    (transfer (uint principal principal (optional (buff 34))) (response bool uint))
    (get-name () (response (string-ascii 32) uint))
    (get-symbol () (response (string-ascii 10) uint))
    (get-decimals () (response uint uint))
    (get-balance (principal) (response uint uint))
    (get-total-supply () (response uint uint))
    (get-token-uri () (response (optional (string-utf8 256)) uint))
  )
)

(define-constant COMPANY_ADMIN tx-sender)
(define-constant ERR_UNAUTHORIZED (err u600))
(define-constant ERR_INSUFFICIENT_FUNDS (err u601))
(define-constant ERR_INVALID_PARAMS (err u602))
(define-constant ERR_PAYROLL_LOCKED (err u603))
(define-constant ERR_PAYMASTER_EXISTS (err u604))
(define-constant ERR_NOT_PAYMASTER (err u605))
(define-constant ERR_INVALID_RECIPIENT (err u606))
(define-constant ERR_PAYMENT_EXISTS (err u607))

(define-fungible-token salary-tokens u15000000000000000)

(define-data-var company-name (string-ascii 32) "PayrollToken")
(define-data-var token-ticker (string-ascii 10) "SALARY")
(define-data-var token-decimals uint u6)
(define-data-var company-metadata (optional (string-utf8 256)) none)
(define-data-var payroll-active bool true)

(define-map authorized-paymasters principal bool)
(define-map scheduled-payments 
  { payment-id: (buff 32), cycle-period: uint }
  { 
    employee: principal,
    payment-details: (buff 64),
    compensation-amount: uint,
    scheduled-time: uint,
    executed: bool
  }
)

(define-map processed-disbursements
  { disbursement-id: (buff 32), payment-cycle: uint }
  {
    payee: principal,
    amount-paid: uint,
    scheduled-time: uint,
    completed: bool
  }
)

(define-data-var payment-sequence uint u0)

(define-private (is-valid-address (addr principal))
  (not (is-eq addr (as-contract tx-sender)))
)

(define-read-only (get-name)
  (ok (var-get company-name))
)

(define-read-only (get-symbol)
  (ok (var-get token-ticker))
)

(define-read-only (get-decimals)
  (ok (var-get token-decimals))
)

(define-read-only (get-balance (account principal))
  (ok (ft-get-balance salary-tokens account))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply salary-tokens))
)

(define-read-only (get-token-uri)
  (ok (var-get company-metadata))
)

(define-read-only (check-paymaster (paymaster principal))
  (default-to false (map-get? authorized-paymasters paymaster))
)

(define-read-only (payroll-status)
  (ok (var-get payroll-active))
)

(define-read-only (get-scheduled-payment (payment-id (buff 32)) (cycle-period uint))
  (map-get? scheduled-payments { payment-id: payment-id, cycle-period: cycle-period })
)

(define-read-only (get-disbursement (disbursement-id (buff 32)) (payment-cycle uint))
  (map-get? processed-disbursements { disbursement-id: disbursement-id, payment-cycle: payment-cycle })
)

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (or (is-eq tx-sender sender) (is-eq contract-caller sender)) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_PARAMS)
    (asserts! (is-valid-address recipient) ERR_INVALID_RECIPIENT)
    (try! (ft-transfer? salary-tokens amount sender recipient))
    (match memo data (print data) 0x)
    (ok true)
  )
)

(define-public (mint (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender COMPANY_ADMIN) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_PARAMS)
    (asserts! (is-valid-address recipient) ERR_INVALID_RECIPIENT)
    (ft-mint? salary-tokens amount recipient)
  )
)

(define-public (burn (amount uint) (owner principal))
  (begin
    (asserts! (or (is-eq tx-sender owner) (is-eq tx-sender COMPANY_ADMIN)) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_PARAMS)
    (ft-burn? salary-tokens amount owner)
  )
)

(define-public (add-paymaster (paymaster principal))
  (begin
    (asserts! (is-eq tx-sender COMPANY_ADMIN) ERR_UNAUTHORIZED)
    (asserts! (is-valid-address paymaster) ERR_INVALID_RECIPIENT)
    (ok (map-set authorized-paymasters paymaster true))
  )
)

(define-public (remove-paymaster (paymaster principal))
  (begin
    (asserts! (is-eq tx-sender COMPANY_ADMIN) ERR_UNAUTHORIZED)
    (asserts! (is-valid-address paymaster) ERR_INVALID_RECIPIENT)
    (ok (map-set authorized-paymasters paymaster false))
  )
)

(define-public (toggle-payroll)
  (begin
    (asserts! (is-eq tx-sender COMPANY_ADMIN) ERR_UNAUTHORIZED)
    (ok (var-set payroll-active (not (var-get payroll-active))))
  )
)

(define-public (schedule-payment (salary-amount uint) (period-id uint) (employee-details (buff 64)))
  (let
    (
      (seq-num (var-get payment-sequence))
      (payment-hash (sha256 (concat 
                        (concat (unwrap-panic (to-consensus-buff? tx-sender)) 
                                (unwrap-panic (to-consensus-buff? salary-amount))) 
                        (unwrap-panic (to-consensus-buff? seq-num)))))
    )
    (asserts! (var-get payroll-active) ERR_PAYROLL_LOCKED)
    (asserts! (> salary-amount u0) ERR_INVALID_PARAMS)
    (asserts! (> period-id u0) ERR_INVALID_PARAMS)
    (asserts! (> (len employee-details) u0) ERR_INVALID_RECIPIENT)
    (asserts! (is-none (map-get? scheduled-payments { payment-id: payment-hash, cycle-period: period-id })) ERR_PAYMENT_EXISTS)
    
    (try! (ft-burn? salary-tokens salary-amount tx-sender))
    
    (map-set scheduled-payments
      { payment-id: payment-hash, cycle-period: period-id }
      {
        employee: tx-sender,
        payment-details: employee-details,
        compensation-amount: salary-amount,
        scheduled-time: block-height,
        executed: true
      }
    )
    
    (var-set payment-sequence (+ seq-num u1))
    
    (print {
      event: "payment-scheduled",
      payment-hash: payment-hash,
      employee: tx-sender,
      employee-details: employee-details,
      salary-amount: salary-amount,
      period-id: period-id
    })
    
    (ok payment-hash)
  )
)

(define-public (process-disbursement (payout-amount uint) (payee principal) (cycle-number uint) (payment-reference (buff 32)))
  (begin
    (asserts! (var-get payroll-active) ERR_PAYROLL_LOCKED)
    (asserts! (check-paymaster tx-sender) ERR_UNAUTHORIZED)
    (asserts! (> payout-amount u0) ERR_INVALID_PARAMS)
    (asserts! (is-valid-address payee) ERR_INVALID_RECIPIENT)
    (asserts! (> cycle-number u0) ERR_INVALID_PARAMS)
    (asserts! (> (len payment-reference) u0) ERR_INVALID_PARAMS)
    (asserts! (is-none (map-get? processed-disbursements { disbursement-id: payment-reference, payment-cycle: cycle-number })) ERR_PAYMENT_EXISTS)
    
    (try! (ft-mint? salary-tokens payout-amount payee))
    
    (map-set processed-disbursements
      { disbursement-id: payment-reference, payment-cycle: cycle-number }
      {
        payee: payee,
        amount-paid: payout-amount,
        scheduled-time: block-height,
        completed: true
      }
    )
    
    (print {
      event: "disbursement-processed",
      payment-reference: payment-reference,
      payee: payee,
      payout-amount: payout-amount,
      cycle-number: cycle-number
    })
    
    (ok true)
  )
)

(define-public (update-company-metadata (new-metadata (optional (string-utf8 256))))
  (begin
    (asserts! (is-eq tx-sender COMPANY_ADMIN) ERR_UNAUTHORIZED)
    (match new-metadata
      data (var-set company-metadata (some data))
      (var-set company-metadata none)
    )
    (ok true)
  )
)

(begin
  (try! (ft-mint? salary-tokens u7500000000000 COMPANY_ADMIN))
)