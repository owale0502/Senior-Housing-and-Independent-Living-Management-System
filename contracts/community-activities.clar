;; Community Activities Contract
;; Coordinates wellness programs and family involvement

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-INVALID-INPUT (err u501))
(define-constant ERR-NOT-FOUND (err u502))
(define-constant ERR-ALREADY-REGISTERED (err u503))
(define-constant ERR-CAPACITY-FULL (err u504))

;; Data Variables
(define-data-var next-activity-id uint u1)
(define-data-var next-program-id uint u1)

;; Data Maps
(define-map wellness-programs
  { program-id: uint }
  {
    program-name: (string-ascii 100),
    program-type: (string-ascii 50),
    description: (string-ascii 300),
    coordinator: principal,
    schedule: (string-ascii 200),
    max-participants: uint,
    current-participants: uint,
    status: (string-ascii 20),
    start-date: uint,
    end-date: (optional uint)
  }
)

(define-map community-activities
  { activity-id: uint }
  {
    activity-name: (string-ascii 100),
    activity-type: (string-ascii 50),
    description: (string-ascii 300),
    scheduled-date: uint,
    duration-minutes: uint,
    location: (string-ascii 100),
    organizer: principal,
    max-attendees: uint,
    current-attendees: uint,
    family-friendly: bool,
    status: (string-ascii 20)
  }
)

(define-map program-participants
  { program-id: uint, participant: principal }
  {
    enrollment-date: uint,
    participation-level: (string-ascii 20),
    emergency-contact: (string-ascii 200),
    special-needs: (string-ascii 200)
  }
)

(define-map activity-attendees
  { activity-id: uint, attendee: principal }
  {
    registration-date: uint,
    attendee-type: (string-ascii 20),
    special-requirements: (string-ascii 200)
  }
)

(define-map family-contacts
  { resident: principal }
  {
    primary-contact: (string-ascii 200),
    secondary-contact: (string-ascii 200),
    emergency-contact: (string-ascii 200),
    contact-preferences: (string-ascii 100),
    involvement-level: (string-ascii 50)
  }
)

;; Public Functions
(define-public (create-wellness-program
  (program-name (string-ascii 100))
  (program-type (string-ascii 50))
  (description (string-ascii 300))
  (coordinator principal)
  (schedule (string-ascii 200))
  (max-participants uint)
  (start-date uint))
  (let
    (
      (program-id (var-get next-program-id))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len program-name) u0) ERR-INVALID-INPUT)
    (asserts! (> max-participants u0) ERR-INVALID-INPUT)
    (asserts! (>= start-date block-height) ERR-INVALID-INPUT)

    (map-set wellness-programs
      { program-id: program-id }
      {
        program-name: program-name,
        program-type: program-type,
        description: description,
        coordinator: coordinator,
        schedule: schedule,
        max-participants: max-participants,
        current-participants: u0,
        status: "active",
        start-date: start-date,
        end-date: none
      }
    )

    (var-set next-program-id (+ program-id u1))
    (ok program-id)
  )
)

(define-public (create-community-activity
  (activity-name (string-ascii 100))
  (activity-type (string-ascii 50))
  (description (string-ascii 300))
  (scheduled-date uint)
  (duration-minutes uint)
  (location (string-ascii 100))
  (max-attendees uint)
  (family-friendly bool))
  (let
    (
      (activity-id (var-get next-activity-id))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len activity-name) u0) ERR-INVALID-INPUT)
    (asserts! (> duration-minutes u0) ERR-INVALID-INPUT)
    (asserts! (>= scheduled-date block-height) ERR-INVALID-INPUT)

    (map-set community-activities
      { activity-id: activity-id }
      {
        activity-name: activity-name,
        activity-type: activity-type,
        description: description,
        scheduled-date: scheduled-date,
        duration-minutes: duration-minutes,
        location: location,
        organizer: tx-sender,
        max-attendees: max-attendees,
        current-attendees: u0,
        family-friendly: family-friendly,
        status: "scheduled"
      }
    )

    (var-set next-activity-id (+ activity-id u1))
    (ok activity-id)
  )
)

(define-public (enroll-in-program
  (program-id uint)
  (participant principal)
  (participation-level (string-ascii 20))
  (emergency-contact (string-ascii 200))
  (special-needs (string-ascii 200)))
  (let
    (
      (program (unwrap! (map-get? wellness-programs { program-id: program-id }) ERR-NOT-FOUND))
      (current-count (get current-participants program))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    ;; replaced &lt; with native < operator
    (asserts! (< current-count (get max-participants program)) ERR-CAPACITY-FULL)
    (asserts! (is-none (map-get? program-participants { program-id: program-id, participant: participant })) ERR-ALREADY-REGISTERED)

    (map-set program-participants
      { program-id: program-id, participant: participant }
      {
        enrollment-date: block-height,
        participation-level: participation-level,
        emergency-contact: emergency-contact,
        special-needs: special-needs
      }
    )

    (map-set wellness-programs
      { program-id: program-id }
      (merge program { current-participants: (+ current-count u1) })
    )

    (ok true)
  )
)

(define-public (register-for-activity
  (activity-id uint)
  (attendee principal)
  (attendee-type (string-ascii 20))
  (special-requirements (string-ascii 200)))
  (let
    (
      (activity (unwrap! (map-get? community-activities { activity-id: activity-id }) ERR-NOT-FOUND))
      (current-count (get current-attendees activity))
    )
    ;; replaced &lt; with native < operator
    (asserts! (< current-count (get max-attendees activity)) ERR-CAPACITY-FULL)
    (asserts! (is-none (map-get? activity-attendees { activity-id: activity-id, attendee: attendee })) ERR-ALREADY-REGISTERED)

    (map-set activity-attendees
      { activity-id: activity-id, attendee: attendee }
      {
        registration-date: block-height,
        attendee-type: attendee-type,
        special-requirements: special-requirements
      }
    )

    (map-set community-activities
      { activity-id: activity-id }
      (merge activity { current-attendees: (+ current-count u1) })
    )

    (ok true)
  )
)

(define-public (update-family-contacts
  (resident principal)
  (primary-contact (string-ascii 200))
  (secondary-contact (string-ascii 200))
  (emergency-contact (string-ascii 200))
  (contact-preferences (string-ascii 100))
  (involvement-level (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set family-contacts
      { resident: resident }
      {
        primary-contact: primary-contact,
        secondary-contact: secondary-contact,
        emergency-contact: emergency-contact,
        contact-preferences: contact-preferences,
        involvement-level: involvement-level
      }
    )
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-wellness-program (program-id uint))
  (map-get? wellness-programs { program-id: program-id })
)

(define-read-only (get-community-activity (activity-id uint))
  (map-get? community-activities { activity-id: activity-id })
)

(define-read-only (get-program-participation (program-id uint) (participant principal))
  (map-get? program-participants { program-id: program-id, participant: participant })
)

(define-read-only (get-activity-registration (activity-id uint) (attendee principal))
  (map-get? activity-attendees { activity-id: activity-id, attendee: attendee })
)

(define-read-only (get-family-contacts (resident principal))
  (map-get? family-contacts { resident: resident })
)

(define-read-only (get-program-availability (program-id uint))
  (match (map-get? wellness-programs { program-id: program-id })
    program (- (get max-participants program) (get current-participants program))
    u0
  )
)
