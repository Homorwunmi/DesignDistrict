;; DesignDistrict - Architecture and Interior Design Showcase Platform
;; A decentralized platform for architects and designers to showcase work and collaborate

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))

;; Data Variables
(define-data-var project-nonce uint u0)
(define-data-var collaboration-nonce uint u0)
(define-data-var platform-fee uint u250) ;; 2.5% fee in basis points

;; Data Maps
(define-map projects
  uint
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    category: (string-ascii 50),
    image-url: (string-ascii 256),
    created-at: uint,
    likes: uint,
    active: bool
  }
)

(define-map project-collaborators
  { project-id: uint, collaborator: principal }
  {
    role: (string-ascii 50),
    added-at: uint,
    approved: bool
  }
)

(define-map user-profiles
  principal
  {
    username: (string-ascii 50),
    bio: (string-utf8 300),
    specialty: (string-ascii 50),
    portfolio-url: (string-ascii 256),
    joined-at: uint,
    reputation: uint
  }
)

(define-map project-likes
  { project-id: uint, liker: principal }
  bool
)

(define-map collaboration-requests
  uint
  {
    from: principal,
    to: principal,
    project-id: uint,
    message: (string-utf8 200),
    status: (string-ascii 20),
    created-at: uint
  }
)

;; Read-only functions
(define-read-only (get-project (project-id uint))
  (map-get? projects project-id)
)

(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles user)
)

(define-read-only (get-collaboration-request (request-id uint))
  (map-get? collaboration-requests request-id)
)

(define-read-only (is-collaborator (project-id uint) (user principal))
  (match (map-get? project-collaborators { project-id: project-id, collaborator: user })
    collab (get approved collab)
    false
  )
)

(define-read-only (has-liked (project-id uint) (user principal))
  (default-to false (map-get? project-likes { project-id: project-id, liker: user }))
)

(define-read-only (get-platform-fee)
  (var-get platform-fee)
)

(define-read-only (get-project-count)
  (var-get project-nonce)
)

;; Public functions

;; Create user profile
(define-public (create-profile (username (string-ascii 50)) (bio (string-utf8 300)) (specialty (string-ascii 50)) (portfolio-url (string-ascii 256)))
  (let ((user tx-sender))
    (asserts! (is-none (map-get? user-profiles user)) err-already-exists)
    (ok (map-set user-profiles user {
      username: username,
      bio: bio,
      specialty: specialty,
      portfolio-url: portfolio-url,
      joined-at: stacks-block-height,
      reputation: u0
    }))
  )
)

;; Update user profile
(define-public (update-profile (bio (string-utf8 300)) (specialty (string-ascii 50)) (portfolio-url (string-ascii 256)))
  (let ((user tx-sender))
    (match (map-get? user-profiles user)
      profile
        (ok (map-set user-profiles user (merge profile {
          bio: bio,
          specialty: specialty,
          portfolio-url: portfolio-url
        })))
      err-not-found
    )
  )
)

;; Create a new design project
(define-public (create-project 
  (title (string-ascii 100)) 
  (description (string-utf8 500)) 
  (category (string-ascii 50))
  (image-url (string-ascii 256)))
  (let 
    (
      (project-id (+ (var-get project-nonce) u1))
      (creator tx-sender)
    )
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)
    (map-set projects project-id {
      creator: creator,
      title: title,
      description: description,
      category: category,
      image-url: image-url,
      created-at: stacks-block-height,
      likes: u0,
      active: true
    })
    (var-set project-nonce project-id)
    (ok project-id)
  )
)

;; Like a project
(define-public (like-project (project-id uint))
  (let 
    (
      (liker tx-sender)
      (project (unwrap! (map-get? projects project-id) err-not-found))
    )
    (asserts! (not (has-liked project-id liker)) err-already-exists)
    (asserts! (get active project) err-invalid-input)
    (map-set project-likes { project-id: project-id, liker: liker } true)
    (map-set projects project-id (merge project {
      likes: (+ (get likes project) u1)
    }))
    (ok true)
  )
)

;; Unlike a project
(define-public (unlike-project (project-id uint))
  (let 
    (
      (liker tx-sender)
      (project (unwrap! (map-get? projects project-id) err-not-found))
    )
    (asserts! (has-liked project-id liker) err-not-found)
    (map-delete project-likes { project-id: project-id, liker: liker })
    (map-set projects project-id (merge project {
      likes: (- (get likes project) u1)
    }))
    (ok true)
  )
)

;; Send collaboration request
(define-public (send-collaboration-request 
  (to principal) 
  (project-id uint) 
  (message (string-utf8 200)))
  (let 
    (
      (request-id (+ (var-get collaboration-nonce) u1))
      (from tx-sender)
      (project (unwrap! (map-get? projects project-id) err-not-found))
    )
    (asserts! (is-eq (get creator project) from) err-unauthorized)
    (asserts! (get active project) err-invalid-input)
    (map-set collaboration-requests request-id {
      from: from,
      to: to,
      project-id: project-id,
      message: message,
      status: "pending",
      created-at: stacks-block-height
    })
    (var-set collaboration-nonce request-id)
    (ok request-id)
  )
)

;; Accept collaboration request
(define-public (accept-collaboration (request-id uint))
  (let 
    (
      (request (unwrap! (map-get? collaboration-requests request-id) err-not-found))
      (acceptor tx-sender)
    )
    (asserts! (is-eq (get to request) acceptor) err-unauthorized)
    (asserts! (is-eq (get status request) "pending") err-invalid-input)
    (map-set collaboration-requests request-id (merge request {
      status: "accepted"
    }))
    (map-set project-collaborators 
      { project-id: (get project-id request), collaborator: acceptor }
      {
        role: "collaborator",
        added-at: stacks-block-height,
        approved: true
      }
    )
    (ok true)
  )
)

;; Reject collaboration request
(define-public (reject-collaboration (request-id uint))
  (let 
    (
      (request (unwrap! (map-get? collaboration-requests request-id) err-not-found))
      (rejector tx-sender)
    )
    (asserts! (is-eq (get to request) rejector) err-unauthorized)
    (asserts! (is-eq (get status request) "pending") err-invalid-input)
    (map-set collaboration-requests request-id (merge request {
      status: "rejected"
    }))
    (ok true)
  )
)

;; Update project (only creator or approved collaborators)
(define-public (update-project 
  (project-id uint) 
  (description (string-utf8 500)) 
  (image-url (string-ascii 256)))
  (let 
    (
      (project (unwrap! (map-get? projects project-id) err-not-found))
      (updater tx-sender)
    )
    (asserts! 
      (or 
        (is-eq (get creator project) updater)
        (is-collaborator project-id updater)
      ) 
      err-unauthorized
    )
    (asserts! (get active project) err-invalid-input)
    (ok (map-set projects project-id (merge project {
      description: description,
      image-url: image-url
    })))
  )
)

;; Deactivate project (only creator)
(define-public (deactivate-project (project-id uint))
  (let 
    (
      (project (unwrap! (map-get? projects project-id) err-not-found))
    )
    (asserts! (is-eq (get creator project) tx-sender) err-unauthorized)
    (ok (map-set projects project-id (merge project {
      active: false
    })))
  )
)

;; Admin function to update platform fee
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u1000) err-invalid-input) ;; Max 10% fee
    (ok (var-set platform-fee new-fee))
  )
)