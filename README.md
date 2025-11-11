# DesignDistrict Smart Contract

A decentralized architecture and interior design showcase platform built on the Stacks blockchain using Clarity smart contracts.

## Overview

DesignDistrict enables architects, interior designers, and creative professionals to showcase their work, build portfolios, collaborate with peers, and engage with a community of design enthusiasts—all on a transparent, decentralized platform.

## Features

### 👤 User Profiles
- Create professional profiles with username, bio, specialty, and portfolio URL
- Update profile information anytime
- Track reputation and membership duration
- Build your design identity on-chain

### 🏗️ Project Showcase
- Create design projects with detailed descriptions
- Categorize projects (Architecture, Interior Design, Landscape, etc.)
- Upload project images via URL
- Track project creation timestamps
- Activate/deactivate projects as needed

### 💙 Social Engagement
- Like and unlike projects
- Real-time like counters
- Discover trending designs
- Build community recognition

### 🤝 Collaboration System
- Send collaboration invitations to other designers
- Accept or reject collaboration requests
- Approved collaborators can edit projects
- Role-based permissions (creator vs collaborator)
- Transparent collaboration history

### 🔒 Security & Permissions
- Only project creators can invite collaborators
- Only invited users can respond to requests
- Edit permissions limited to creators and approved collaborators
- Ownership verification for all critical operations

## Smart Contract Functions

### Read-Only Functions

```clarity
(get-project (project-id uint))
```
Returns project details including creator, title, description, category, image URL, timestamps, likes, and active status.

```clarity
(get-user-profile (user principal))
```
Returns user profile information including username, bio, specialty, portfolio URL, join date, and reputation.

```clarity
(get-collaboration-request (request-id uint))
```
Returns collaboration request details including sender, recipient, project ID, message, status, and creation time.

```clarity
(is-collaborator (project-id uint) (user principal))
```
Checks if a user is an approved collaborator on a specific project.

```clarity
(has-liked (project-id uint) (user principal))
```
Checks if a user has liked a specific project.

```clarity
(get-platform-fee)
```
Returns the current platform fee in basis points.

```clarity
(get-project-count)
```
Returns the total number of projects created.

### Public Functions

#### Profile Management

```clarity
(create-profile 
  (username (string-ascii 50))
  (bio (string-utf8 300))
  (specialty (string-ascii 50))
  (portfolio-url (string-ascii 256)))
```
Creates a new user profile. Each address can only create one profile.

```clarity
(update-profile 
  (bio (string-utf8 300))
  (specialty (string-ascii 50))
  (portfolio-url (string-ascii 256)))
```
Updates an existing user profile. Username cannot be changed.

#### Project Management

```clarity
(create-project 
  (title (string-ascii 100))
  (description (string-utf8 500))
  (category (string-ascii 50))
  (image-url (string-ascii 256)))
```
Creates a new design project. Returns the project ID.

```clarity
(update-project 
  (project-id uint)
  (description (string-utf8 500))
  (image-url (string-ascii 256)))
```
Updates project description and image. Only available to project creator and approved collaborators.

```clarity
(deactivate-project (project-id uint))
```
Deactivates a project. Only the project creator can deactivate their projects.

#### Social Features

```clarity
(like-project (project-id uint))
```
Likes a project. Each user can only like a project once.

```clarity
(unlike-project (project-id uint))
```
Removes a like from a project.

#### Collaboration

```clarity
(send-collaboration-request 
  (to principal)
  (project-id uint)
  (message (string-utf8 200)))
```
Sends a collaboration invitation. Only project creators can send invitations.

```clarity
(accept-collaboration (request-id uint))
```
Accepts a collaboration request. Adds the user as an approved collaborator.

```clarity
(reject-collaboration (request-id uint))
```
Rejects a collaboration request.

#### Admin Functions

```clarity
(set-platform-fee (new-fee uint))
```
Updates the platform fee. Only contract owner can call this function. Maximum fee is 10% (1000 basis points).

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Function can only be called by contract owner |
| u101 | err-not-found | Requested resource does not exist |
| u102 | err-unauthorized | Caller is not authorized for this action |
| u103 | err-already-exists | Resource already exists (e.g., duplicate like) |
| u104 | err-invalid-input | Input validation failed |

## Data Structures

### Project
```clarity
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
```

### User Profile
```clarity
{
  username: (string-ascii 50),
  bio: (string-utf8 300),
  specialty: (string-ascii 50),
  portfolio-url: (string-ascii 256),
  joined-at: uint,
  reputation: uint
}
```

### Collaboration Request
```clarity
{
  from: principal,
  to: principal,
  project-id: uint,
  message: (string-utf8 200),
  status: (string-ascii 20),
  created-at: uint
}
```

## Deployment

### Prerequisites
- Clarinet CLI installed
- Stacks wallet with STX for deployment

### Steps

1. **Clone and Setup**
```bash
git clone <repository-url>
cd design-district
clarinet integrate
```

2. **Test Locally**
```bash
clarinet test
```

3. **Deploy to Testnet**
```bash
clarinet deploy --testnet
```

4. **Deploy to Mainnet**
```bash
clarinet deploy --mainnet
```

## Usage Examples

### Creating a Profile
```clarity
(contract-call? .design-district create-profile 
  "JohnArchitect" 
  "Award-winning architect specializing in sustainable design"
  "Sustainable Architecture"
  "https://myportfolio.com")
```

### Creating a Project
```clarity
(contract-call? .design-district create-project
  "Eco-Friendly Residence"
  "A modern sustainable home with solar panels and green roof"
  "Residential Architecture"
  "https://images.example.com/project1.jpg")
```

### Liking a Project
```clarity
(contract-call? .design-district like-project u1)
```

### Sending Collaboration Request
```clarity
(contract-call? .design-district send-collaboration-request
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u1
  "Would love to collaborate on this sustainable design!")
```

## Security Considerations

- **Immutable Ownership**: Project creators cannot be changed
- **Permission Checks**: All write operations validate caller permissions
- **Input Validation**: String lengths and data types are strictly enforced
- **Status Verification**: Collaboration requests must be in "pending" status to be accepted/rejected
- **Active Status**: Inactive projects cannot be liked or updated

## Future Enhancements

- NFT minting for featured projects
- Reputation scoring system
- Tipping mechanism for projects
- Portfolio verification badges
- Design competitions and voting
- Multi-signature project ownership
- Project categories expansion
- Comment system for projects

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Submit a pull request

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub