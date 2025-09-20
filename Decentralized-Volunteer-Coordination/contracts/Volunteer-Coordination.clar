;; Decentralized Volunteer Coordination Smart Contract
;; Version: 1.0.0
;; Author: Smart Contract Developer

;; Error constants
(define-constant ERR-NOT-AUTHORIZED u100)
(define-constant ERR-VOLUNTEER-NOT-FOUND u101)
(define-constant ERR-EVENT-NOT-FOUND u102)
(define-constant ERR-ALREADY-REGISTERED u103)
(define-constant ERR-EVENT-FULL u104)
(define-constant ERR-INVALID-PARAMETERS u105)
(define-constant ERR-EVENT-ENDED u106)
(define-constant ERR-NOT-SIGNED-UP u107)
(define-constant ERR-ALREADY-COMPLETED u108)

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Data variables
(define-data-var next-volunteer-id uint u1)
(define-data-var next-event-id uint u1)

;; Volunteer data structure
(define-map volunteers
  { volunteer-id: uint }
  {
    address: principal,
    name: (string-ascii 50),
    skills: (string-ascii 200),
    reputation-score: uint,
    events-completed: uint,
    is-active: bool
  }
)

;; Event data structure
(define-map events
  { event-id: uint }
  {
    organizer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    required-skills: (string-ascii 200),
    max-volunteers: uint,
    current-volunteers: uint,
    start-block: uint,
    end-block: uint,
    reputation-reward: uint,
    is-active: bool
  }
)

;; Event sign-ups
(define-map event-signups
  { event-id: uint, volunteer-id: uint }
  {
    signed-up-block: uint,
    completed: bool,
    confirmed-by-organizer: bool
  }
)

;; Volunteer lookup by address
(define-map volunteer-by-address
  { address: principal }
  { volunteer-id: uint }
)

;; Helper functions

;; Get volunteer by address
(define-read-only (get-volunteer-by-address (address principal))
  (match (map-get? volunteer-by-address { address: address })
    volunteer-data (map-get? volunteers { volunteer-id: (get volunteer-id volunteer-data) })
    none
  )
)

;; Get volunteer ID by address
(define-read-only (get-volunteer-id-by-address (address principal))
  (match (map-get? volunteer-by-address { address: address })
    volunteer-data (some (get volunteer-id volunteer-data))
    none
  )
)

;; Check if volunteer exists
(define-read-only (volunteer-exists (volunteer-id uint))
  (is-some (map-get? volunteers { volunteer-id: volunteer-id }))
)

;; Check if event exists
(define-read-only (event-exists (event-id uint))
  (is-some (map-get? events { event-id: event-id }))
)

;; Public functions

;; Register as a volunteer
(define-public (register-volunteer (name (string-ascii 50)) (skills (string-ascii 200)))
  (let
    (
      (volunteer-id (var-get next-volunteer-id))
      (caller tx-sender)
    )
    (asserts! (is-none (get-volunteer-by-address caller)) (err ERR-ALREADY-REGISTERED))
    (asserts! (> (len name) u0) (err ERR-INVALID-PARAMETERS))
    
    (map-set volunteers
      { volunteer-id: volunteer-id }
      {
        address: caller,
        name: name,
        skills: skills,
        reputation-score: u0,
        events-completed: u0,
        is-active: true
      }
    )
    
    (map-set volunteer-by-address
      { address: caller }
      { volunteer-id: volunteer-id }
    )
    
    (var-set next-volunteer-id (+ volunteer-id u1))
    (ok volunteer-id)
  )
)

;; Update volunteer profile
(define-public (update-volunteer-profile (name (string-ascii 50)) (skills (string-ascii 200)))
  (let
    (
      (caller tx-sender)
      (volunteer-id-response (get-volunteer-id-by-address caller))
    )
    (asserts! (is-some volunteer-id-response) (err ERR-VOLUNTEER-NOT-FOUND))
    (asserts! (> (len name) u0) (err ERR-INVALID-PARAMETERS))
    
    (let
      (
        (volunteer-id (unwrap-panic volunteer-id-response))
        (current-volunteer (unwrap-panic (map-get? volunteers { volunteer-id: volunteer-id })))
      )
      (map-set volunteers
        { volunteer-id: volunteer-id }
        (merge current-volunteer { name: name, skills: skills })
      )
      (ok true)
    )
  )
)

;; Create a volunteer event
(define-public (create-event 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (required-skills (string-ascii 200))
  (max-volunteers uint)
  (duration-blocks uint)
  (reputation-reward uint)
)
  (let
    (
      (event-id (var-get next-event-id))
      (caller tx-sender)
      (start-block block-height)
      (end-block (+ block-height duration-blocks))
    )
    (asserts! (> (len title) u0) (err ERR-INVALID-PARAMETERS))
    (asserts! (> max-volunteers u0) (err ERR-INVALID-PARAMETERS))
    (asserts! (> duration-blocks u0) (err ERR-INVALID-PARAMETERS))
    
    (map-set events
      { event-id: event-id }
      {
        organizer: caller,
        title: title,
        description: description,
        required-skills: required-skills,
        max-volunteers: max-volunteers,
        current-volunteers: u0,
        start-block: start-block,
        end-block: end-block,
        reputation-reward: reputation-reward,
        is-active: true
      }
    )
    
    (var-set next-event-id (+ event-id u1))
    (ok event-id)
  )
)

;; Sign up for an event
(define-public (sign-up-for-event (event-id uint))
  (let
    (
      (caller tx-sender)
      (volunteer-id-response (get-volunteer-id-by-address caller))
      (event-data (map-get? events { event-id: event-id }))
    )
    (asserts! (is-some volunteer-id-response) (err ERR-VOLUNTEER-NOT-FOUND))
    (asserts! (is-some event-data) (err ERR-EVENT-NOT-FOUND))
    
    (let
      (
        (volunteer-id (unwrap-panic volunteer-id-response))
        (event (unwrap-panic event-data))
        (existing-signup (map-get? event-signups { event-id: event-id, volunteer-id: volunteer-id }))
      )
      (asserts! (is-none existing-signup) (err ERR-ALREADY-REGISTERED))
      (asserts! (< (get current-volunteers event) (get max-volunteers event)) (err ERR-EVENT-FULL))
      (asserts! (< block-height (get end-block event)) (err ERR-EVENT-ENDED))
      (asserts! (get is-active event) (err ERR-EVENT-ENDED))
      
      (map-set event-signups
        { event-id: event-id, volunteer-id: volunteer-id }
        {
          signed-up-block: block-height,
          completed: false,
          confirmed-by-organizer: false
        }
      )
      
      (map-set events
        { event-id: event-id }
        (merge event { current-volunteers: (+ (get current-volunteers event) u1) })
      )
      
      (ok true)
    )
  )
)

;; Confirm volunteer completion (organizer only)
(define-public (confirm-volunteer-completion (event-id uint) (volunteer-id uint))
  (let
    (
      (caller tx-sender)
      (event-data (map-get? events { event-id: event-id }))
      (signup-data (map-get? event-signups { event-id: event-id, volunteer-id: volunteer-id }))
      (volunteer-data (map-get? volunteers { volunteer-id: volunteer-id }))
    )
    (asserts! (is-some event-data) (err ERR-EVENT-NOT-FOUND))
    (asserts! (is-some signup-data) (err ERR-NOT-SIGNED-UP))
    (asserts! (is-some volunteer-data) (err ERR-VOLUNTEER-NOT-FOUND))
    
    (let
      (
        (event (unwrap-panic event-data))
        (signup (unwrap-panic signup-data))
        (volunteer (unwrap-panic volunteer-data))
      )
      (asserts! (is-eq caller (get organizer event)) (err ERR-NOT-AUTHORIZED))
      (asserts! (not (get confirmed-by-organizer signup)) (err ERR-ALREADY-COMPLETED))
      
      ;; Update signup record
      (map-set event-signups
        { event-id: event-id, volunteer-id: volunteer-id }
        (merge signup { completed: true, confirmed-by-organizer: true })
      )
      
      ;; Update volunteer reputation and completed events
      (map-set volunteers
        { volunteer-id: volunteer-id }
        (merge volunteer {
          reputation-score: (+ (get reputation-score volunteer) (get reputation-reward event)),
          events-completed: (+ (get events-completed volunteer) u1)
        })
      )
      
      (ok true)
    )
  )
)

;; Read-only functions

;; Get volunteer details
(define-read-only (get-volunteer (volunteer-id uint))
  (map-get? volunteers { volunteer-id: volunteer-id })
)

;; Get event details
(define-read-only (get-event (event-id uint))
  (map-get? events { event-id: event-id })
)

;; Get signup details
(define-read-only (get-signup (event-id uint) (volunteer-id uint))
  (map-get? event-signups { event-id: event-id, volunteer-id: volunteer-id })
)

;; Get next volunteer ID
(define-read-only (get-next-volunteer-id)
  (var-get next-volunteer-id)
)

;; Get next event ID
(define-read-only (get-next-event-id)
  (var-get next-event-id)
)

;; Get volunteer reputation
(define-read-only (get-volunteer-reputation (volunteer-id uint))
  (match (map-get? volunteers { volunteer-id: volunteer-id })
    volunteer (some (get reputation-score volunteer))
    none
  )
)