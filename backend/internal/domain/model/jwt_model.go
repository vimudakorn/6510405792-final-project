package model

import "github.com/google/uuid"

// type JWTClaims struct {
// 	ProfileID uuid.UUID
// 	TokenType string
// 	TokenID   uuid.UUID
// 	ExpiresAt int64
// 	IssuedAt  int64
// }

type JWTAccessClaims struct {
	UserID    uuid.UUID
	ProfileID uuid.UUID
	Roles     []string
	TokenType string
	ExpiresAt int64
	IssuedAt  int64
}

type JWTRefreshClaims struct {
	UserID    uuid.UUID
	ProfileID uuid.UUID
	TokenType string
	ExpiresAt int64
	IssuedAt  int64
}
