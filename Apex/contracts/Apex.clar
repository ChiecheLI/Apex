;; Apex - Stacks Community Governance & Participation Framework
;; A smart contract for decentralized member engagement with motion voting and shared resource allocation

;; Constants
(define-constant APEX-GOVERNANCE tx-sender)
(define-constant MOTION-DURATION u1008) ;; ~7 days in blocks
(define-constant MIN-MEMBER-STAKE u1000000) ;; Minimum tokens to initiate motion
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-MOTION-NOT-FOUND (err u101))
(define-constant ERR-VOTING-PERIOD-EXPIRED (err u102))
(define-constant ERR-MEMBER-ALREADY-VOTED (err u103))
(define-constant ERR-INSUFFICIENT-MEMBER-STAKE (err u104))
(define-constant ERR-INVALID-MOTION-CATEGORY (err u105))

;; Data Maps
(define-map community-motions
  { motion-id: uint }
  {
    initiator: principal,
    motion-headline: (string-ascii 256),
    motion-details: (string-ascii 1024),
    affirmative-count: uint,
    negative-count: uint,
    initiated-block: uint,
    completion-block: uint,
    motion-status: (string-ascii 16),
    motion-category: (string-ascii 32),
    metadata-payload: (optional (buff 256))
  }
)

(define-map member-votes
  { motion-id: uint, member: principal }
  { vote-preference: (string-ascii 8), stake-used: uint }
)

(define-map member-stakes
  { member: principal }
  { staked-balance: uint, stake-recorded-block: uint }
)

(define-map resource-pool
  { account: principal }
  { available-amount: uint }
)

;; Data Variables
(define-data-var motion-counter uint u0)
(define-data-var aggregate-member-stakes uint u0)

;; Get next motion ID
(define-private (get-next-motion-id)
  (let ((counter (var-get motion-counter)))
    (var-set motion-counter (+ counter u1))
    counter
  )
)

;; Initiate a new motion
(define-public (initiate-motion (headline (string-ascii 256)) (details (string-ascii 1024)) (category (string-ascii 32)))
  (let (
    (initiator-stake (default-to u0 (get staked-balance (map-get? member-stakes { member: tx-sender }))))
    (mid (get-next-motion-id))
    (completion (+ burn-block-height MOTION-DURATION))
  )
    (asserts! (>= initiator-stake MIN-MEMBER-STAKE) ERR-INSUFFICIENT-MEMBER-STAKE)
    (asserts! (or (is-eq category "budget-proposal") (is-eq category "governance-update") (is-eq category "feature-addition")) ERR-INVALID-MOTION-CATEGORY)
    (map-insert community-motions
      { motion-id: mid }
      {
        initiator: tx-sender,
        motion-headline: headline,
        motion-details: details,
        affirmative-count: u0,
        negative-count: u0,
        initiated-block: burn-block-height,
        completion-block: completion,
        motion-status: "voting",
        motion-category: category,
        metadata-payload: none
      }
    )
    (ok mid)
  )
)

;; Record member stake for participation
(define-public (record-member-stake (amount uint))
  (let ((current-stake (default-to u0 (get staked-balance (map-get? member-stakes { member: tx-sender })))))
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set member-stakes
      { member: tx-sender }
      { staked-balance: (+ current-stake amount), stake-recorded-block: burn-block-height }
    )
    (var-set aggregate-member-stakes (+ (var-get aggregate-member-stakes) amount))
    (ok true)
  )
)

;; Submit member vote on motion
(define-public (submit-member-vote (motion-id uint) (preference (string-ascii 8)))
  (let (
    (motion (unwrap! (map-get? community-motions { motion-id: motion-id }) ERR-MOTION-NOT-FOUND))
    (member-stake (default-to u0 (get staked-balance (map-get? member-stakes { member: tx-sender }))))
    (existing-vote (map-get? member-votes { motion-id: motion-id, member: tx-sender }))
  )
    (asserts! (is-eq (get motion-status motion) "voting") ERR-VOTING-PERIOD-EXPIRED)
    (asserts! (< burn-block-height (get completion-block motion)) ERR-VOTING-PERIOD-EXPIRED)
    (asserts! (is-none existing-vote) ERR-MEMBER-ALREADY-VOTED)
    (asserts! (> member-stake u0) ERR-INSUFFICIENT-MEMBER-STAKE)
    (asserts! (or (is-eq preference "for") (is-eq preference "against")) ERR-MOTION-NOT-FOUND)
    
    (if (is-eq preference "for")
      (map-set community-motions
        { motion-id: motion-id }
        (merge motion { affirmative-count: (+ (get affirmative-count motion) member-stake) })
      )
      (map-set community-motions
        { motion-id: motion-id }
        (merge motion { negative-count: (+ (get negative-count motion) member-stake) })
      )
    )
    
    (map-insert member-votes
      { motion-id: motion-id, member: tx-sender }
      { vote-preference: preference, stake-used: member-stake }
    )
    (ok true)
  )
)

;; Conclude motion voting and determine outcome
(define-public (conclude-motion-voting (motion-id uint))
  (let ((motion (unwrap! (map-get? community-motions { motion-id: motion-id }) ERR-MOTION-NOT-FOUND)))
    (asserts! (>= burn-block-height (get completion-block motion)) ERR-VOTING-PERIOD-EXPIRED)
    (asserts! (is-eq (get motion-status motion) "voting") ERR-MOTION-NOT-FOUND)
    
    (if (> (get affirmative-count motion) (get negative-count motion))
      (map-set community-motions
        { motion-id: motion-id }
        (merge motion { motion-status: "approved" })
      )
      (map-set community-motions
        { motion-id: motion-id }
        (merge motion { motion-status: "rejected" })
      )
    )
    (ok true)
  )
)

;; Reduce member stake
(define-public (reduce-member-stake (amount uint))
  (let ((stake-record (unwrap! (map-get? member-stakes { member: tx-sender }) ERR-INSUFFICIENT-MEMBER-STAKE)))
    (asserts! (>= (get staked-balance stake-record) amount) ERR-INSUFFICIENT-MEMBER-STAKE)
    (try! (stx-transfer? amount (as-contract tx-sender) tx-sender))
    (map-set member-stakes
      { member: tx-sender }
      { staked-balance: (- (get staked-balance stake-record) amount), stake-recorded-block: (get stake-recorded-block stake-record) }
    )
    (var-set aggregate-member-stakes (- (var-get aggregate-member-stakes) amount))
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-motion-details (motion-id uint))
  (map-get? community-motions { motion-id: motion-id })
)

(define-read-only (get-member-vote-record (motion-id uint) (member principal))
  (map-get? member-votes { motion-id: motion-id, member: member })
)

(define-read-only (get-member-stake-info (member principal))
  (map-get? member-stakes { member: member })
)

(define-read-only (get-total-member-stakes)
  (var-get aggregate-member-stakes)
)

(define-read-only (get-motion-count)
  (var-get motion-counter)
)