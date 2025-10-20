;; Pirate's Bounty Treasure Raid - Maritime Plunder Distribution

;; Constants
(define-constant CAPTAIN-BLACKBEARD tx-sender)
(define-constant ERR-MUTINY-FORBIDDEN (err u300))
(define-constant ERR-HARBOR-CLOSED (err u301))
(define-constant ERR-VOYAGE-ACTIVE (err u302))
(define-constant ERR-DOUBLOONS-LACKING (err u303))
(define-constant ERR-NO-CREW (err u304))
(define-constant ERR-VOYAGE-COMPLETE (err u305))
(define-constant ERR-INVALID-ORDERS (err u306))
(define-constant ERR-NOT-FIRST-MATE (err u307))
(define-constant ERR-CHEST-OPENED (err u308))

;; Data Variables
(define-data-var harbor-open bool false)
(define-data-var boarding-fee uint u1000000)
(define-data-var raid-conclusion-block uint u0)
(define-data-var first-mate (optional principal) none)
(define-data-var chest-opened bool false)
(define-data-var minimum-crew-size uint u5)
(define-data-var max-shares-per-pirate uint u10)
(define-data-var captains-cut-rate uint u5)

;; Maps
(define-map pirate-shares principal uint)
(define-map crew-roster {berth: uint} {pirate: principal})
(define-map pirate-berths principal uint)

;; Variables
(define-data-var total-crew uint u0)
(define-data-var total-shares-issued uint u0)

;; Private Functions
(define-private (is-captain)
  (is-eq tx-sender CAPTAIN-BLACKBEARD)
)

(define-private (is-harbor-active)
  (var-get harbor-open)
)

(define-private (recruit-pirate (scallywag principal))
  (let (
    (current-crew (var-get total-crew))
    (next-berth (+ current-crew u1))
  )
    (map-insert crew-roster {berth: next-berth} {pirate: scallywag})
    (map-insert pirate-berths scallywag next-berth)
    (var-set total-crew next-berth)
  )
)

(define-private (spin-the-wheel (fortune-seed uint))
  (let (
    (pirate-formula (+ (var-get total-crew) fortune-seed block-height))
    (lucky-berth (mod pirate-formula (var-get total-crew)))
  )
    (if (is-eq lucky-berth u0)
      u1
      (+ lucky-berth u1)
    )
  )
)

(define-private (calculate-captains-cut (booty-total uint))
  (/ (* booty-total (var-get captains-cut-rate)) u100)
)

;; Public Functions
(define-public (launch-raid (voyage-duration uint) (boarding-cost uint) (min-crew uint) (max-shares uint))
  (begin
    (asserts! (is-captain) ERR-MUTINY-FORBIDDEN)
    (asserts! (not (is-harbor-active)) ERR-VOYAGE-ACTIVE)
    (asserts! (> voyage-duration u0) ERR-INVALID-ORDERS)
    (asserts! (> boarding-cost u0) ERR-INVALID-ORDERS)
    (asserts! (>= min-crew u2) ERR-INVALID-ORDERS)
    (asserts! (> max-shares u0) ERR-INVALID-ORDERS)
    (var-set harbor-open true)
    (var-set boarding-fee boarding-cost)
    (var-set raid-conclusion-block (+ block-height voyage-duration))
    (var-set minimum-crew-size min-crew)
    (var-set max-shares-per-pirate max-shares)
    (var-set chest-opened false)
    (var-set total-crew u0)
    (var-set total-shares-issued u0)
    (ok true)
  )
)

(define-public (buy-shares (share-amount uint))
  (let (
    (buccaneer tx-sender)
    (cost (var-get boarding-fee))
    (total-doubloons (* cost share-amount))
    (current-shares (default-to u0 (map-get? pirate-shares buccaneer)))
    (new-share-total (+ current-shares share-amount))
  )
    (asserts! (is-harbor-active) ERR-HARBOR-CLOSED)
    (asserts! (<= block-height (var-get raid-conclusion-block)) ERR-VOYAGE-COMPLETE)
    (asserts! (>= (stx-get-balance buccaneer) total-doubloons) ERR-DOUBLOONS-LACKING)
    (asserts! (<= new-share-total (var-get max-shares-per-pirate)) ERR-INVALID-ORDERS)
    (try! (stx-transfer? total-doubloons buccaneer (as-contract tx-sender)))
    (map-set pirate-shares buccaneer new-share-total)
    (match (map-get? pirate-berths buccaneer)
      berth true
      (recruit-pirate buccaneer)
    )
    (var-set total-shares-issued (+ (var-get total-shares-issued) share-amount))
    (ok new-share-total)
  )
)

(define-public (choose-first-mate)
  (begin
    (asserts! (is-captain) ERR-MUTINY-FORBIDDEN)
    (asserts! (is-harbor-active) ERR-HARBOR-CLOSED)
    (asserts! (>= block-height (var-get raid-conclusion-block)) ERR-HARBOR-CLOSED)
    (let (
      (crew-count (var-get total-crew))
      (fortune-seed block-height)
    )
      (asserts! (>= crew-count (var-get minimum-crew-size)) ERR-NO-CREW)
      (let (
        (chosen-berth (spin-the-wheel fortune-seed))
        (mate-record (unwrap! (map-get? crew-roster {berth: chosen-berth}) ERR-NO-CREW))
      )
        (var-set first-mate (some (get pirate mate-record)))
        (var-set harbor-open false)
        (ok (get pirate mate-record))
      )
    )
  )
)

(define-public (claim-treasure-chest)
  (let (
    (claimer tx-sender)
    (mate (unwrap! (var-get first-mate) ERR-NO-CREW))
  )
    (asserts! (is-eq claimer mate) ERR-NOT-FIRST-MATE)
    (asserts! (not (var-get chest-opened)) ERR-CHEST-OPENED)
    (let (
      (total-booty (var-get total-shares-issued))
      (captains-cut (calculate-captains-cut total-booty))
      (mate-treasure (- total-booty captains-cut))
    )
      (try! (as-contract (stx-transfer? mate-treasure tx-sender mate)))
      (var-set chest-opened true)
      (ok mate-treasure)
    )
  )
)

(define-read-only (get-boarding-fee)
  (ok (var-get boarding-fee))
)

(define-read-only (get-voyage-status)
  (ok {
    active: (var-get harbor-open),
    conclusion-block: (var-get raid-conclusion-block),
    current-block: block-height,
    total-shares: (var-get total-shares-issued),
    crew-count: (var-get total-crew),
    minimum-crew: (var-get minimum-crew-size),
    max-shares-per-pirate: (var-get max-shares-per-pirate)
  })
)

(define-read-only (get-pirate-shares (buccaneer principal))
  (ok (default-to u0 (map-get? pirate-shares buccaneer)))
)

(define-read-only (get-first-mate)
  (ok (var-get first-mate))
)

(define-read-only (get-chest-status)
  (ok {
    opened: (var-get chest-opened),
    total-booty: (var-get total-shares-issued)
  })
)

(define-public (collect-captains-share)
  (begin
    (asserts! (is-captain) ERR-MUTINY-FORBIDDEN)
    (asserts! (not (is-harbor-active)) ERR-HARBOR-CLOSED)
    (asserts! (var-get chest-opened) ERR-CHEST-OPENED)
    (let (
      (total-plunder (var-get total-shares-issued))
      (captains-share (calculate-captains-cut total-plunder))
    )
      (try! (as-contract (stx-transfer? captains-share tx-sender CAPTAIN-BLACKBEARD)))
      (ok captains-share)
    )
  )
)

(define-public (abandon-voyage)
  (begin
    (asserts! (is-captain) ERR-MUTINY-FORBIDDEN)
    (asserts! (is-harbor-active) ERR-HARBOR-CLOSED)
    (asserts! (< (var-get total-crew) (var-get minimum-crew-size)) ERR-INVALID-ORDERS)
    (var-set harbor-open false)
    (ok true)
  )
)

(define-public (process-pirate-refund)
  (let (
    (pirate tx-sender)
    (share-count (default-to u0 (map-get? pirate-shares pirate)))
    (refund-doubloons (* share-count (var-get boarding-fee)))
  )
    (asserts! (not (is-harbor-active)) ERR-VOYAGE-ACTIVE)
    (asserts! (> share-count u0) ERR-INVALID-ORDERS)
    (try! (as-contract (stx-transfer? refund-doubloons tx-sender pirate)))
    (map-delete pirate-shares pirate)
    (map-delete pirate-berths pirate)
    (var-set total-shares-issued (- (var-get total-shares-issued) share-count))
    (ok refund-doubloons)
  )
)