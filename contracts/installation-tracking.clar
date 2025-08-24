;; Installation Tracking Contract
;; Tracks material installation and building code compliance

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-INSTALLATION-NOT-FOUND (err u301))
(define-constant ERR-INSTALLATION-EXISTS (err u302))
(define-constant ERR-INVALID-INPUT (err u303))
(define-constant ERR-NOT-INSPECTOR (err u304))

;; Data Variables
(define-data-var next-installation-id uint u1)

;; Data Maps
(define-map installations
  { installation-id: uint }
  {
    material-id: uint,
    building-project: (string-ascii 200),
    installer: principal,
    installation-date: uint,
    location: (string-ascii 300),
    inspector: (optional principal),
    compliance-verified: bool,
    building-codes: (string-ascii 200),
    inspection-notes: (string-ascii 500)
  }
)

(define-map authorized-installers
  { installer: principal }
  {
    authorized: bool,
    license-number: (string-ascii 50),
    specializations: (string-ascii 200),
    registration-date: uint
  }
)

(define-map authorized-inspectors
  { inspector: principal }
  {
    authorized: bool,
    jurisdiction: (string-ascii 100),
    certification: (string-ascii 100),
    registration-date: uint
  }
)

(define-map building-projects
  { project-id: (string-ascii 100) }
  {
    project-name: (string-ascii 200),
    location: (string-ascii 300),
    developer: principal,
    start-date: uint,
    target-completion: uint,
    building-codes: (string-ascii 200)
  }
)

(define-map project-installations
  { project-id: (string-ascii 100) }
  { installation-ids: (list 200 uint) }
)

;; Authorization Functions
(define-public (authorize-installer
  (installer principal)
  (license-number (string-ascii 50))
  (specializations (string-ascii 200))
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len license-number) u0) ERR-INVALID-INPUT)
    (ok (map-set authorized-installers
      { installer: installer }
      {
        authorized: true,
        license-number: license-number,
        specializations: specializations,
        registration-date: block-height
      }
    ))
  )
)

(define-public (authorize-inspector
  (inspector principal)
  (jurisdiction (string-ascii 100))
  (certification (string-ascii 100))
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len jurisdiction) u0) ERR-INVALID-INPUT)
    (ok (map-set authorized-inspectors
      { inspector: inspector }
      {
        authorized: true,
        jurisdiction: jurisdiction,
        certification: certification,
        registration-date: block-height
      }
    ))
  )
)

;; Building Project Management
(define-public (register-building-project
  (project-id (string-ascii 100))
  (project-name (string-ascii 200))
  (location (string-ascii 300))
  (target-completion uint)
  (building-codes (string-ascii 200))
)
  (begin
    (asserts! (> (len project-id) u0) ERR-INVALID-INPUT)
    (asserts! (> (len project-name) u0) ERR-INVALID-INPUT)
    (asserts! (> target-completion block-height) ERR-INVALID-INPUT)

    (ok (map-set building-projects
      { project-id: project-id }
      {
        project-name: project-name,
        location: location,
        developer: tx-sender,
        start-date: block-height,
        target-completion: target-completion,
        building-codes: building-codes
      }
    ))
  )
)

;; Installation Tracking Functions
(define-public (record-installation
  (material-id uint)
  (building-project (string-ascii 200))
  (location (string-ascii 300))
  (building-codes (string-ascii 200))
)
  (let
    (
      (installation-id (var-get next-installation-id))
      (installer-auth (map-get? authorized-installers { installer: tx-sender }))
    )
    (asserts! (is-some installer-auth) ERR-NOT-AUTHORIZED)
    (asserts! (get authorized (unwrap-panic installer-auth)) ERR-NOT-AUTHORIZED)
    (asserts! (> material-id u0) ERR-INVALID-INPUT)
    (asserts! (> (len building-project) u0) ERR-INVALID-INPUT)

    (map-set installations
      { installation-id: installation-id }
      {
        material-id: material-id,
        building-project: building-project,
        installer: tx-sender,
        installation-date: block-height,
        location: location,
        inspector: none,
        compliance-verified: false,
        building-codes: building-codes,
        inspection-notes: ""
      }
    )

    (var-set next-installation-id (+ installation-id u1))
    (ok installation-id)
  )
)

(define-public (assign-inspector (installation-id uint) (inspector principal))
  (let
    (
      (installation (map-get? installations { installation-id: installation-id }))
      (inspector-auth (map-get? authorized-inspectors { inspector: inspector }))
    )
    (asserts! (is-some installation) ERR-INSTALLATION-NOT-FOUND)
    (asserts! (is-some inspector-auth) ERR-NOT-INSPECTOR)
    (asserts! (get authorized (unwrap-panic inspector-auth)) ERR-NOT-INSPECTOR)
    (asserts! (is-eq tx-sender (get installer (unwrap-panic installation))) ERR-NOT-AUTHORIZED)

    (ok (map-set installations
      { installation-id: installation-id }
      (merge (unwrap-panic installation) { inspector: (some inspector) })
    ))
  )
)

(define-public (verify-compliance
  (installation-id uint)
  (inspection-notes (string-ascii 500))
)
  (let
    (
      (installation (map-get? installations { installation-id: installation-id }))
    )
    (asserts! (is-some installation) ERR-INSTALLATION-NOT-FOUND)
    (asserts! (is-eq (some tx-sender) (get inspector (unwrap-panic installation))) ERR-NOT-AUTHORIZED)

    (ok (map-set installations
      { installation-id: installation-id }
      (merge (unwrap-panic installation)
        {
          compliance-verified: true,
          inspection-notes: inspection-notes
        })
    ))
  )
)

(define-public (update-installation-status
  (installation-id uint)
  (new-notes (string-ascii 500))
)
  (let
    (
      (installation (map-get? installations { installation-id: installation-id }))
    )
    (asserts! (is-some installation) ERR-INSTALLATION-NOT-FOUND)
    (asserts! (is-eq tx-sender (get installer (unwrap-panic installation))) ERR-NOT-AUTHORIZED)

    (ok (map-set installations
      { installation-id: installation-id }
      (merge (unwrap-panic installation) { inspection-notes: new-notes })
    ))
  )
)

;; Read-only Functions
(define-read-only (get-installation (installation-id uint))
  (map-get? installations { installation-id: installation-id })
)

(define-read-only (is-installer-authorized (installer principal))
  (match (map-get? authorized-installers { installer: installer })
    auth-record (get authorized auth-record)
    false
  )
)

(define-read-only (is-inspector-authorized (inspector principal))
  (match (map-get? authorized-inspectors { inspector: inspector })
    auth-record (get authorized auth-record)
    false
  )
)

(define-read-only (get-building-project (project-id (string-ascii 100)))
  (map-get? building-projects { project-id: project-id })
)

(define-read-only (is-installation-compliant (installation-id uint))
  (match (map-get? installations { installation-id: installation-id })
    installation (get compliance-verified installation)
    false
  )
)

(define-read-only (get-installer-info (installer principal))
  (map-get? authorized-installers { installer: installer })
)

(define-read-only (get-inspector-info (inspector principal))
  (map-get? authorized-inspectors { inspector: inspector })
)
