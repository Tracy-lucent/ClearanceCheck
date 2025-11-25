;; title: ClearanceCheck
;; version: 1.0.0
;; summary: Demonstrates no violent offenses or sex crime convictions without exposing full criminal history
;; description: This contract allows authorized verifiers to issue clearance certificates
;; that prove an individual has no violent offenses or sex crime convictions, while
;; maintaining privacy of their complete criminal history.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-already-verified (err u102))
(define-constant err-not-found (err u103))
(define-constant err-expired (err u104))
(define-constant err-revoked (err u105))

;; Clearance validity period (in blocks, approximately 1 year = ~52,560 blocks)
(define-constant clearance-validity-period u52560)

;; data vars
;;

;; data maps
;;

;; Map of authorized verifiers (e.g., government agencies, background check services)
(define-map authorized-verifiers principal bool)

;; Map of clearance certificates
;; Stores clearance status for individuals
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

;; Map to track verification history count (for transparency)
(define-map verification-count principal uint)

;; public functions
;;

;; Initialize contract owner as first authorized verifier
(map-set authorized-verifiers contract-owner true)

;; Add a new authorized verifier (only contract owner)
(define-public (add-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-verifiers verifier true))
    )
)

;; Remove an authorized verifier (only contract owner)
(define-public (remove-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-verifiers verifier))
    )
)

;; Issue a clearance certificate
;; Only authorized verifiers can issue certificates
;; is-clear: true means NO violent offenses or sex crimes found
(define-public (issue-clearance (subject principal) (is-clear bool))
    (let
        (
            (current-height stacks-block-height)
            (expiry-height (+ stacks-block-height clearance-validity-period))
        )
        (asserts! (is-authorized-verifier tx-sender) err-not-authorized)
        (map-set clearance-certificates subject
            {
                verified-by: tx-sender,
                issue-height: current-height,
                expiry-height: expiry-height,
                is-clear: is-clear,
                revoked: false
            }
        )
        (map-set verification-count subject
            (+ (default-to u0 (map-get? verification-count subject)) u1)
        )
        (ok true)
    )
)

;; Revoke a clearance certificate
;; Only the original issuer or contract owner can revoke
(define-public (revoke-clearance (subject principal))
    (let
        (
            (cert (unwrap! (map-get? clearance-certificates subject) err-not-found))
        )
        (asserts!
            (or
                (is-eq tx-sender (get verified-by cert))
                (is-eq tx-sender contract-owner)
            )
            err-not-authorized
        )
        (ok (map-set clearance-certificates subject
            (merge cert { revoked: true })
        ))
    )
)

;; Renew an existing clearance certificate
;; Only authorized verifiers can renew
(define-public (renew-clearance (subject principal) (is-clear bool))
    (begin
        (asserts! (is-authorized-verifier tx-sender) err-not-authorized)
        (asserts! (is-some (map-get? clearance-certificates subject)) err-not-found)
        (issue-clearance subject is-clear)
    )
)

;; read only functions
;;

;; Check if a principal is an authorized verifier
(define-read-only (is-authorized-verifier (verifier principal))
    (default-to false (map-get? authorized-verifiers verifier))
)

;; Get clearance status for a subject
;; Returns the certificate details if it exists
(define-read-only (get-clearance (subject principal))
    (map-get? clearance-certificates subject)
)

;; Verify if clearance is valid and current
;; Returns true only if: certificate exists, is-clear is true, not expired, not revoked
(define-read-only (is-clearance-valid (subject principal))
    (match (map-get? clearance-certificates subject)
        cert (and
            (get is-clear cert)
            (not (get revoked cert))
            (<= stacks-block-height (get expiry-height cert))
        )
        false
    )
)

;; Check if clearance exists (regardless of validity)
(define-read-only (has-clearance (subject principal))
    (is-some (map-get? clearance-certificates subject))
)

;; Get verification count for a subject
(define-read-only (get-verification-count (subject principal))
    (default-to u0 (map-get? verification-count subject))
)

;; Get clearance expiry status
(define-read-only (get-expiry-info (subject principal))
    (match (map-get? clearance-certificates subject)
        cert (ok {
            expiry-height: (get expiry-height cert),
            is-expired: (> stacks-block-height (get expiry-height cert)),
            blocks-remaining: (if (> (get expiry-height cert) stacks-block-height)
                (- (get expiry-height cert) stacks-block-height)
                u0
            )
        })
        err-not-found
    )
)

;; private functions
;;
