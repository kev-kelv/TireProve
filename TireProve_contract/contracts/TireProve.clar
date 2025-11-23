;; title: TireProve
;; version: 1.0.0
;; summary: Supply chain protocol for natural rubber batch tokenization
;; description: A blockchain-based system for tokenizing natural rubber batches with
;;              on-chain fair trade and ethical origin verification, ensuring transparency
;;              and traceability throughout the supply chain.

;; traits
;;

;; token definitions
;; Non-fungible token for unique rubber batches
(define-non-fungible-token rubber-batch uint)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-batch-not-found (err u102))
(define-constant err-batch-already-exists (err u103))
(define-constant err-invalid-certifier (err u104))
(define-constant err-already-certified (err u105))
(define-constant err-invalid-transfer (err u106))
(define-constant err-batch-not-certified (err u107))
(define-constant err-invalid-status (err u108))

;; Certification types
(define-constant cert-fair-trade u1)
(define-constant cert-organic u2)
(define-constant cert-rainforest-alliance u3)
(define-constant cert-ethical-origin u4)

;; Batch status
(define-constant status-harvested u1)
(define-constant status-processed u2)
(define-constant status-in-transit u3)
(define-constant status-delivered u4)

;; data vars
;;
(define-data-var batch-nonce uint u0)

;; data maps
;;

;; Authorized certifiers who can verify fair trade and ethical origin
(define-map authorized-certifiers principal bool)

;; Rubber batch metadata
(define-map rubber-batches
    uint
    {
        producer: principal,
        origin-location: (string-ascii 100),
        harvest-date: uint,
        weight-kg: uint,
        quality-grade: (string-ascii 20),
        status: uint,
        current-holder: principal,
        certifications: uint,  ;; Bitmap of certifications
        certified-by: (optional principal),
        certification-date: (optional uint),
        metadata-uri: (optional (string-ascii 256))
    }
)

;; Track batch ownership history for full supply chain transparency
(define-map batch-history
    {batch-id: uint, sequence: uint}
    {
        from: principal,
        to: principal,
        timestamp: uint,
        status: uint
    }
)

;; Track the number of history entries per batch
(define-map batch-history-count uint uint)

;; Fair trade premium payments
(define-map fair-trade-premiums
    uint
    {
        amount: uint,
        paid-by: principal,
        paid-at: uint
    }
)

;; public functions
;;

;; Initialize contract with owner as first authorized certifier
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-certifiers contract-owner true))
    )
)

;; Add an authorized certifier (only contract owner)
(define-public (add-certifier (certifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-certifiers certifier true))
    )
)

;; Remove an authorized certifier (only contract owner)
(define-public (remove-certifier (certifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-certifiers certifier))
    )
)

;; Register a new rubber batch (by producer)
(define-public (register-batch
    (origin-location (string-ascii 100))
    (harvest-date uint)
    (weight-kg uint)
    (quality-grade (string-ascii 20))
    (metadata-uri (optional (string-ascii 256))))
    (let
        (
            (batch-id (+ (var-get batch-nonce) u1))
        )
        ;; Create the batch record
        (map-set rubber-batches batch-id {
            producer: tx-sender,
            origin-location: origin-location,
            harvest-date: harvest-date,
            weight-kg: weight-kg,
            quality-grade: quality-grade,
            status: status-harvested,
            current-holder: tx-sender,
            certifications: u0,
            certified-by: none,
            certification-date: none,
            metadata-uri: metadata-uri
        })

        ;; Mint the NFT
        (try! (nft-mint? rubber-batch batch-id tx-sender))

        ;; Initialize history
        (map-set batch-history {batch-id: batch-id, sequence: u0} {
            from: tx-sender,
            to: tx-sender,
            timestamp: stacks-block-height,
            status: status-harvested
        })
        (map-set batch-history-count batch-id u1)

        ;; Increment batch nonce
        (var-set batch-nonce batch-id)

        (ok batch-id)
    )
)

;; Certify a batch (by authorized certifier)
(define-public (certify-batch
    (batch-id uint)
    (certification-types uint))
    (let
        (
            (batch (unwrap! (map-get? rubber-batches batch-id) err-batch-not-found))
        )
        ;; Verify certifier is authorized
        (asserts! (default-to false (map-get? authorized-certifiers tx-sender)) err-invalid-certifier)

        ;; Verify not already certified
        (asserts! (is-none (get certified-by batch)) err-already-certified)

        ;; Update batch with certifications
        (map-set rubber-batches batch-id (merge batch {
            certifications: certification-types,
            certified-by: (some tx-sender),
            certification-date: (some stacks-block-height)
        }))

        (ok true)
    )
)

;; Transfer batch to next party in supply chain
(define-public (transfer-batch (batch-id uint) (recipient principal))
    (let
        (
            (batch (unwrap! (map-get? rubber-batches batch-id) err-batch-not-found))
            (history-count (default-to u0 (map-get? batch-history-count batch-id)))
        )
        ;; Verify sender is current holder
        (asserts! (is-eq tx-sender (get current-holder batch)) err-not-authorized)

        ;; Transfer the NFT
        (try! (nft-transfer? rubber-batch batch-id tx-sender recipient))

        ;; Update current holder
        (map-set rubber-batches batch-id (merge batch {
            current-holder: recipient
        }))

        ;; Add to history
        (map-set batch-history {batch-id: batch-id, sequence: history-count} {
            from: tx-sender,
            to: recipient,
            timestamp: stacks-block-height,
            status: (get status batch)
        })
        (map-set batch-history-count batch-id (+ history-count u1))

        (ok true)
    )
)

;; Update batch status (by current holder)
(define-public (update-status (batch-id uint) (new-status uint))
    (let
        (
            (batch (unwrap! (map-get? rubber-batches batch-id) err-batch-not-found))
        )
        ;; Verify sender is current holder
        (asserts! (is-eq tx-sender (get current-holder batch)) err-not-authorized)

        ;; Verify valid status
        (asserts! (and (>= new-status status-harvested) (<= new-status status-delivered)) err-invalid-status)

        ;; Update status
        (map-set rubber-batches batch-id (merge batch {
            status: new-status
        }))

        (ok true)
    )
)

;; Pay fair trade premium (by buyer)
(define-public (pay-fair-trade-premium (batch-id uint) (amount uint))
    (let
        (
            (batch (unwrap! (map-get? rubber-batches batch-id) err-batch-not-found))
        )
        ;; Verify batch exists and is certified with fair trade
        (asserts! (> (bit-and (get certifications batch) cert-fair-trade) u0) err-batch-not-certified)

        ;; Transfer STX from buyer to producer
        (try! (stx-transfer? amount tx-sender (get producer batch)))

        ;; Record premium payment
        (map-set fair-trade-premiums batch-id {
            amount: amount,
            paid-by: tx-sender,
            paid-at: stacks-block-height
        })

        (ok true)
    )
)

;; read only functions
;;

;; Get batch information
(define-read-only (get-batch (batch-id uint))
    (ok (map-get? rubber-batches batch-id))
)

;; Get batch owner
(define-read-only (get-batch-owner (batch-id uint))
    (ok (nft-get-owner? rubber-batch batch-id))
)

;; Get batch history entry
(define-read-only (get-batch-history (batch-id uint) (sequence uint))
    (ok (map-get? batch-history {batch-id: batch-id, sequence: sequence}))
)

;; Get total history entries for a batch
(define-read-only (get-batch-history-count (batch-id uint))
    (ok (default-to u0 (map-get? batch-history-count batch-id)))
)

;; Check if principal is authorized certifier
(define-read-only (is-certifier (principal-address principal))
    (ok (default-to false (map-get? authorized-certifiers principal-address)))
)

;; Check if batch has specific certification
(define-read-only (has-certification (batch-id uint) (cert-type uint))
    (match (map-get? rubber-batches batch-id)
        batch (ok (> (bit-and (get certifications batch) cert-type) u0))
        (err err-batch-not-found)
    )
)

;; Get fair trade premium info
(define-read-only (get-fair-trade-premium (batch-id uint))
    (ok (map-get? fair-trade-premiums batch-id))
)

;; Get current batch nonce (total batches registered)
(define-read-only (get-total-batches)
    (ok (var-get batch-nonce))
)

;; Verify complete supply chain (batch must be certified and delivered)
(define-read-only (verify-supply-chain (batch-id uint))
    (match (map-get? rubber-batches batch-id)
        batch (ok {
            is-certified: (is-some (get certified-by batch)),
            is-delivered: (is-eq (get status batch) status-delivered),
            has-ethical-cert: (> (bit-and (get certifications batch) cert-ethical-origin) u0),
            producer: (get producer batch),
            current-holder: (get current-holder batch)
        })
        (err err-batch-not-found)
    )
)

;; private functions
;;
