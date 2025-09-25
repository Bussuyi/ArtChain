;; ArtChain: Creative Arts Portfolio Platform
;; Version: 1.0.0

(define-data-var portfolio-coordinator principal tx-sender)
(define-data-var artwork-gallery uint u0)
(define-data-var creativity-token-rate uint u90) ;; creativity tokens per artwork cycle
(define-data-var last-token-creation uint u0) ;; last block when tokens were created

(define-map artist-portfolios principal uint)

;; Helper function to ensure only the portfolio coordinator can perform certain actions
(define-private (is-portfolio-coordinator (caller principal))
  (begin
    (asserts! (is-eq caller (var-get portfolio-coordinator)) (err u500))
    (ok true)))

;; Initialize the creative arts platform
(define-public (launch-arts-network (coordinator principal))
  (begin
    (asserts! (is-none (map-get? artist-portfolios coordinator)) (err u501))
    (var-set portfolio-coordinator coordinator)
    (ok "ArtChain arts network launched")))

;; Submit creative artworks
(define-public (submit-creative-artworks (artwork-pieces uint))
  (begin
    (asserts! (> artwork-pieces u0) (err u502))
    (let ((current-portfolio (default-to u0 (map-get? artist-portfolios tx-sender))))
      (map-set artist-portfolios tx-sender (+ current-portfolio artwork-pieces))
      (var-set artwork-gallery (+ (var-get artwork-gallery) artwork-pieces))
      (ok (+ current-portfolio artwork-pieces)))))

;; Distribute creativity tokens for all artists
(define-public (distribute-creativity-tokens)
  (begin
    (try! (is-portfolio-coordinator tx-sender))
    (let ((current-block stacks-block-height)
          (previous-creation (var-get last-token-creation)))
      (asserts! (> current-block previous-creation) (err u503))
      ;; Calculate tokens based on blocks elapsed
      (let ((elapsed (- current-block previous-creation))
            (total-tokens (* elapsed (var-get creativity-token-rate))))
        (var-set last-token-creation current-block)
        (var-set artwork-gallery (+ (var-get artwork-gallery) total-tokens))
        (ok total-tokens)))))

;; Claim artistic rewards and withdraw portfolio
(define-public (claim-artistic-rewards)
  (begin
    (let ((artist-works (default-to u0 (map-get? artist-portfolios tx-sender))))
      (asserts! (> artist-works u0) (err u504))
      (let ((total-gallery (var-get artwork-gallery))
            (new-tokens (* (var-get creativity-token-rate) (- stacks-block-height (var-get last-token-creation))))
            (portfolio-ratio (/ (* artist-works u100000) total-gallery)))
        ;; Calculate rewards based on portfolio ratio
        (let ((reward-amount (/ (* portfolio-ratio new-tokens) u100000)))
          (map-delete artist-portfolios tx-sender)
          (var-set artwork-gallery (- (var-get artwork-gallery) artist-works))
          (ok (+ artist-works reward-amount)))))))

;; Read-only functions
(define-read-only (get-artist-portfolios (artist principal))
  (default-to u0 (map-get? artist-portfolios artist)))

(define-read-only (get-arts-stats)
  {
    coordinator: (var-get portfolio-coordinator),
    total-gallery: (var-get artwork-gallery),
    token-rate: (var-get creativity-token-rate),
    last-creation: (var-get last-token-creation)
  })

(define-read-only (get-artwork-gallery)
  (var-get artwork-gallery))