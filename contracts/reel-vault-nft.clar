;; ReelVault - NFT Film Archive Smart Contract
;; Preserving classic cinema ownership digitally

;; Constants for error handling
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-not-for-sale (err u104))
(define-constant err-insufficient-payment (err u105))
(define-constant err-transfer-failed (err u106))
(define-constant err-invalid-price (err u107))
(define-constant err-invalid-royalty (err u108))
(define-constant err-self-transfer (err u109))
(define-constant err-invalid-edition (err u110))
(define-constant err-invalid-year (err u111))
(define-constant err-invalid-runtime (err u112))
(define-constant err-invalid-rarity (err u113))
(define-constant err-empty-string (err u114))
(define-constant err-unauthorized (err u115))

;; NFT definition
(define-non-fungible-token film-archive uint)

;; Data variables
(define-data-var last-token-id uint u0)
(define-data-var platform-fee-percentage uint u250) ;; 2.5% platform fee
(define-data-var total-films-minted uint u0)
(define-data-var total-sales-volume uint u0)
(define-data-var contract-paused bool false)

;; Rarity tier constants
(define-constant rarity-common u1)
(define-constant rarity-rare u2)
(define-constant rarity-epic u3)
(define-constant rarity-legendary u4)

;; Data maps for film metadata
(define-map film-metadata
  uint
  {
    title: (string-ascii 100),
    director: (string-ascii 50),
    release-year: uint,
    genre: (string-ascii 30),
    runtime-minutes: uint,
    rarity: uint,
    edition-number: uint,
    total-editions: uint,
    mint-timestamp: uint,
    verified: bool
  }
)

;; Map for film descriptions
(define-map film-descriptions
  uint
  (string-ascii 500)
)

;; Map for marketplace listings
(define-map film-listings
  uint
  {
    price: uint,
    seller: principal,
    listed-at: uint
  }
)

;; Map for royalty information
(define-map film-royalties
  uint
  {
    original-minter: principal,
    royalty-percentage: uint
  }
)

;; Map for tracking user collection counts
(define-map user-film-counts
  principal
  uint
)

;; Map for tracking total sales per film
(define-map film-sale-history
  uint
  {
    total-sales: uint,
    last-sale-price: uint,
    highest-sale-price: uint
  }
)

;; Map for curator verification privileges
(define-map curators
  principal
  bool
)

;; Map for tracking films by rarity
(define-map rarity-counts
  uint
  uint
)

;; Read-only functions

(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
  (ok (some (concat "https://reelvault.io/api/film/" (uint-to-ascii token-id))))
)

(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? film-archive token-id))
)

(define-read-only (get-film-metadata (token-id uint))
  (ok (map-get? film-metadata token-id))
)

(define-read-only (get-film-description (token-id uint))
  (ok (map-get? film-descriptions token-id))
)

(define-read-only (get-film-listing (token-id uint))
  (ok (map-get? film-listings token-id))
)

(define-read-only (get-film-royalty-info (token-id uint))
  (ok (map-get? film-royalties token-id))
)

(define-read-only (get-user-film-count (user principal))
  (ok (default-to u0 (map-get? user-film-counts user)))
)

(define-read-only (get-film-sale-history (token-id uint))
  (ok (map-get? film-sale-history token-id))
)

(define-read-only (get-total-films-minted)
  (ok (var-get total-films-minted))
)

(define-read-only (get-total-sales-volume)
  (ok (var-get total-sales-volume))
)

(define-read-only (get-platform-fee)
  (ok (var-get platform-fee-percentage))
)

(define-read-only (is-curator (user principal))
  (ok (default-to false (map-get? curators user)))
)

(define-read-only (is-contract-paused)
  (ok (var-get contract-paused))
)

(define-read-only (get-rarity-count (rarity uint))
  (ok (default-to u0 (map-get? rarity-counts rarity)))
)

(define-read-only (calculate-sale-splits (price uint) (royalty-percentage uint))
  (let
    (
      (platform-fee (/ (* price (var-get platform-fee-percentage)) u10000))
      (royalty-amount (/ (* price royalty-percentage) u10000))
      (seller-amount (- (- price platform-fee) royalty-amount))
    )
    (ok {
      platform-fee: platform-fee,
      royalty-amount: royalty-amount,
      seller-amount: seller-amount
    })
  )
)

;; Helper function to convert uint to ascii (simplified)
(define-read-only (uint-to-ascii (value uint))
  (if (<= value u9)
    (unwrap-panic (element-at "0123456789" value))
    "id"
  )
)

;; Private functions

(define-private (increment-user-count (user principal))
  (let
    (
      (current-count (default-to u0 (map-get? user-film-counts user)))
    )
    (map-set user-film-counts user (+ current-count u1))
  )
)

(define-private (decrement-user-count (user principal))
  (let
    (
      (current-count (default-to u0 (map-get? user-film-counts user)))
    )
    (if (> current-count u0)
      (map-set user-film-counts user (- current-count u1))
      false
    )
  )
)

(define-private (increment-rarity-count (rarity uint))
  (let
    (
      (current-count (default-to u0 (map-get? rarity-counts rarity)))
    )
    (map-set rarity-counts rarity (+ current-count u1))
  )
)

(define-private (update-sale-history (token-id uint) (sale-price uint))
  (let
    (
      (history (default-to 
        { total-sales: u0, last-sale-price: u0, highest-sale-price: u0 }
        (map-get? film-sale-history token-id)
      ))
      (new-total-sales (+ (get total-sales history) u1))
      (new-highest (if (> sale-price (get highest-sale-price history)) 
                     sale-price 
                     (get highest-sale-price history)))
    )
    (map-set film-sale-history token-id {
      total-sales: new-total-sales,
      last-sale-price: sale-price,
      highest-sale-price: new-highest
    })
  )
)

;; Public functions

(define-public (mint-film 
  (title (string-ascii 100))
  (director (string-ascii 50))
  (release-year uint)
  (genre (string-ascii 30))
  (runtime-minutes uint)
  (description (string-ascii 500))
  (rarity uint)
  (edition-number uint)
  (total-editions uint)
  (royalty-percentage uint)
)
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
      (mint-timestamp stacks-block-height)
    )
    ;; Validation checks
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (> (len title) u0) err-empty-string)
    (asserts! (> (len director) u0) err-empty-string)
    (asserts! (and (>= release-year u1888) (<= release-year u2100)) err-invalid-year)
    (asserts! (and (> runtime-minutes u0) (<= runtime-minutes u1000)) err-invalid-runtime)
    (asserts! (and (>= rarity rarity-common) (<= rarity rarity-legendary)) err-invalid-rarity)
    (asserts! (and (> edition-number u0) (<= edition-number total-editions)) err-invalid-edition)
    (asserts! (<= royalty-percentage u5000) err-invalid-royalty) ;; Max 50% royalty
    
    ;; Mint the NFT
    (try! (nft-mint? film-archive token-id tx-sender))
    
    ;; Store metadata
    (map-set film-metadata token-id {
      title: title,
      director: director,
      release-year: release-year,
      genre: genre,
      runtime-minutes: runtime-minutes,
      rarity: rarity,
      edition-number: edition-number,
      total-editions: total-editions,
      mint-timestamp: mint-timestamp,
      verified: false
    })
    
    ;; Store description
    (map-set film-descriptions token-id description)
    
    ;; Store royalty information
    (map-set film-royalties token-id {
      original-minter: tx-sender,
      royalty-percentage: royalty-percentage
    })
    
    ;; Update counters
    (var-set last-token-id token-id)
    (var-set total-films-minted (+ (var-get total-films-minted) u1))
    (increment-user-count tx-sender)
    (increment-rarity-count rarity)
    
    (ok token-id)
  )
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (asserts! (not (is-eq sender recipient)) err-self-transfer)
    
    ;; Remove any active listing
    (map-delete film-listings token-id)
    
    ;; Transfer the NFT
    (try! (nft-transfer? film-archive token-id sender recipient))
    
    ;; Update user counts
    (decrement-user-count sender)
    (increment-user-count recipient)
    
    (ok true)
  )
)

(define-public (list-film-for-sale (token-id uint) (price uint))
  (let
    (
      (token-owner (unwrap! (nft-get-owner? film-archive token-id) err-token-not-found))
    )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (asserts! (> price u0) err-invalid-price)
    
    (map-set film-listings token-id {
      price: price,
      seller: tx-sender,
      listed-at: stacks-block-height
    })
    
    (ok true)
  )
)

(define-public (unlist-film (token-id uint))
  (let
    (
      (token-owner (unwrap! (nft-get-owner? film-archive token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (asserts! (map-delete film-listings token-id) err-not-for-sale)
    
    (ok true)
  )
)

(define-public (purchase-film (token-id uint))
  (let
    (
      (listing (unwrap! (map-get? film-listings token-id) err-not-for-sale))
      (price (get price listing))
      (seller (get seller listing))
      (royalty-info (unwrap! (map-get? film-royalties token-id) err-token-not-found))
      (original-minter (get original-minter royalty-info))
      (royalty-percentage (get royalty-percentage royalty-info))
      (splits (unwrap! (calculate-sale-splits price royalty-percentage) err-transfer-failed))
    )
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (not (is-eq tx-sender seller)) err-self-transfer)
    
    ;; Transfer payment to seller
    (try! (stx-transfer? (get seller-amount splits) tx-sender seller))
    
    ;; Transfer royalty to original minter (if not the seller)
    (if (not (is-eq seller original-minter))
      (try! (stx-transfer? (get royalty-amount splits) tx-sender original-minter))
      true
    )
    
    ;; Transfer platform fee to contract owner
    (try! (stx-transfer? (get platform-fee splits) tx-sender contract-owner))
    
    ;; Transfer NFT to buyer
    (try! (nft-transfer? film-archive token-id seller tx-sender))
    
    ;; Remove listing
    (map-delete film-listings token-id)
    
    ;; Update user counts
    (decrement-user-count seller)
    (increment-user-count tx-sender)
    
    ;; Update sale history
    (update-sale-history token-id price)
    
    ;; Update total sales volume
    (var-set total-sales-volume (+ (var-get total-sales-volume) price))
    
    (ok true)
  )
)

(define-public (burn-film (token-id uint))
  (let
    (
      (token-owner (unwrap! (nft-get-owner? film-archive token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    
    ;; Remove listing if exists
    (map-delete film-listings token-id)
    
    ;; Burn the NFT
    (try! (nft-burn? film-archive token-id token-owner))
    
    ;; Update user count
    (decrement-user-count token-owner)
    
    (ok true)
  )
)

;; Administrative functions

(define-public (verify-film (token-id uint))
  (let
    (
      (metadata (unwrap! (map-get? film-metadata token-id) err-token-not-found))
      (is-curator (default-to false (map-get? curators tx-sender)))
    )
    (asserts! (or (is-eq tx-sender contract-owner) is-curator) err-owner-only)
    
    (map-set film-metadata token-id (merge metadata { verified: true }))
    
    (ok true)
  )
)

(define-public (add-curator (curator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set curators curator true)
    (ok true)
  )
)

(define-public (remove-curator (curator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-delete curators curator)
    (ok true)
  )
)

(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u1000) err-invalid-price) ;; Max 10% fee
    (var-set platform-fee-percentage new-fee)
    (ok true)
  )
)

(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

(define-public (update-film-description (token-id uint) (new-description (string-ascii 500)))
  (let
    (
      (token-owner (unwrap! (nft-get-owner? film-archive token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (asserts! (> (len new-description) u0) err-empty-string)
    
    (map-set film-descriptions token-id new-description)
    
    (ok true)
  )
)

;; title: reel-vault-nft
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

