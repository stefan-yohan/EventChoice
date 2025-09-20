
;; title: EventChoice
;; version: 1.0.0
;; summary: A decentralized system for group activity planning and entertainment decisions
;; description: This contract allows users to create events, propose activity choices, and vote on the best option for group activities

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-EVENT-NOT-FOUND (err u101))
(define-constant ERR-CHOICE-NOT-FOUND (err u102))
(define-constant ERR-VOTING-ENDED (err u103))
(define-constant ERR-VOTING-NOT-ENDED (err u104))
(define-constant ERR-ALREADY-VOTED (err u105))
(define-constant ERR-INVALID-CHOICE (err u106))
(define-constant ERR-EVENT-ENDED (err u107))

;; Data variables
(define-data-var next-event-id uint u1)
(define-data-var next-choice-id uint u1)

;; Data maps

;; Event structure
(define-map events uint {
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    voting-end-block: uint,
    is-finalized: bool,
    winning-choice: (optional uint),
    total-votes: uint
})

;; Choice structure for each event
(define-map event-choices uint {
    event-id: uint,
    choice-id: uint,
    title: (string-ascii 100),
    description: (string-ascii 300),
    votes: uint,
    creator: principal
})

;; Track votes by user per event
(define-map user-votes {event-id: uint, user: principal} uint)

;; Track all choices for an event
(define-map event-choice-list uint (list 20 uint))

;; Public functions

;; Create a new event for group decision making
(define-public (create-event (title (string-ascii 100)) (description (string-ascii 500)) (voting-duration uint))
    (let ((event-id (var-get next-event-id))
          (voting-end (+ block-height voting-duration)))
        (map-set events event-id {
            creator: tx-sender,
            title: title,
            description: description,
            voting-end-block: voting-end,
            is-finalized: false,
            winning-choice: none,
            total-votes: u0
        })
        (map-set event-choice-list event-id (list))
        (var-set next-event-id (+ event-id u1))
        (ok event-id)
    )
)

;; Add a choice to an existing event
(define-public (add-choice (event-id uint) (title (string-ascii 100)) (description (string-ascii 300)))
    (let ((event (unwrap! (map-get? events event-id) ERR-EVENT-NOT-FOUND))
          (choice-id (var-get next-choice-id))
          (current-choices (default-to (list) (map-get? event-choice-list event-id))))
        ;; Check if event exists and voting hasn't ended
        (asserts! (<= block-height (get voting-end-block event)) ERR-VOTING-ENDED)

        ;; Create the choice
        (map-set event-choices choice-id {
            event-id: event-id,
            choice-id: choice-id,
            title: title,
            description: description,
            votes: u0,
            creator: tx-sender
        })

        ;; Add choice to event's choice list
        (map-set event-choice-list event-id (unwrap! (as-max-len? (append current-choices choice-id) u20) ERR-INVALID-CHOICE))
        (var-set next-choice-id (+ choice-id u1))
        (ok choice-id)
    )
)

;; Vote for a choice in an event
(define-public (vote (event-id uint) (choice-id uint))
    (let ((event (unwrap! (map-get? events event-id) ERR-EVENT-NOT-FOUND))
          (choice (unwrap! (map-get? event-choices choice-id) ERR-CHOICE-NOT-FOUND))
          (user-vote-key {event-id: event-id, user: tx-sender}))

        ;; Validate voting conditions
        (asserts! (<= block-height (get voting-end-block event)) ERR-VOTING-ENDED)
        (asserts! (is-none (map-get? user-votes user-vote-key)) ERR-ALREADY-VOTED)
        (asserts! (is-eq (get event-id choice) event-id) ERR-INVALID-CHOICE)

        ;; Record the vote
        (map-set user-votes user-vote-key choice-id)

        ;; Update choice vote count
        (map-set event-choices choice-id (merge choice {votes: (+ (get votes choice) u1)}))

        ;; Update event total votes
        (map-set events event-id (merge event {total-votes: (+ (get total-votes event) u1)}))

        (ok true)
    )
)

;; Finalize an event and determine the winner
(define-public (finalize-event (event-id uint))
    (let ((event (unwrap! (map-get? events event-id) ERR-EVENT-NOT-FOUND))
          (choices (default-to (list) (map-get? event-choice-list event-id))))

        ;; Check if voting has ended and event isn't already finalized
        (asserts! (> block-height (get voting-end-block event)) ERR-VOTING-NOT-ENDED)
        (asserts! (not (get is-finalized event)) ERR-EVENT-ENDED)

        ;; Find winning choice
        (let ((winning-choice (fold find-winner choices none)))
            (map-set events event-id (merge event {
                is-finalized: true,
                winning-choice: winning-choice
            }))
            (ok winning-choice)
        )
    )
)

;; Read-only functions

;; Get event details
(define-read-only (get-event (event-id uint))
    (map-get? events event-id)
)

;; Get choice details
(define-read-only (get-choice (choice-id uint))
    (map-get? event-choices choice-id)
)

;; Get all choices for an event
(define-read-only (get-event-choices (event-id uint))
    (map-get? event-choice-list event-id)
)

;; Get user's vote for an event
(define-read-only (get-user-vote (event-id uint) (user principal))
    (map-get? user-votes {event-id: event-id, user: user})
)

;; Check if user has voted in an event
(define-read-only (has-user-voted (event-id uint) (user principal))
    (is-some (map-get? user-votes {event-id: event-id, user: user}))
)

;; Get current event counter
(define-read-only (get-next-event-id)
    (var-get next-event-id)
)

;; Get current choice counter
(define-read-only (get-next-choice-id)
    (var-get next-choice-id)
)

;; Private functions

;; Helper function to find the choice with the most votes
(define-private (find-winner (choice-id uint) (current-winner (optional uint)))
    (let ((choice (unwrap! (map-get? event-choices choice-id) current-winner)))
        (match current-winner
            winner (let ((winner-choice (unwrap! (map-get? event-choices winner) current-winner)))
                (if (> (get votes choice) (get votes winner-choice))
                    (some choice-id)
                    current-winner
                )
            )
            (some choice-id)
        )
    )
)

;; Helper function to check if voting is active for an event
(define-read-only (is-voting-active (event-id uint))
    (match (map-get? events event-id)
        event (and
            (<= block-height (get voting-end-block event))
            (not (get is-finalized event))
        )
        false
    )
)
