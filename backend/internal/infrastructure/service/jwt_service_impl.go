package service

import (
	"errors"
	"fmt"
	"time"

	"github.com/golang-jwt/jwt/v5"
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
)

// jwtServiceImpl implements the JWTService interface
type jwtServiceImpl struct {
	accessSecretKey        []byte
	refreshSecretKey       []byte
	accessTokenExpiration  time.Duration
	refreshTokenExpiration time.Duration
	issuer                 string
}

// NewJWTService creates a new JWT service instance
func NewJWTServiceImpl(
	accessSecretKey string,
	refreshSecretKey string,
	accessTokenExpiration time.Duration,
	refreshTokenExpiration time.Duration,
	issuer string,
) service.JWTService {
	return &jwtServiceImpl{
		accessSecretKey:        []byte(accessSecretKey),
		refreshSecretKey:       []byte(refreshSecretKey),
		accessTokenExpiration:  accessTokenExpiration,
		refreshTokenExpiration: refreshTokenExpiration,
		issuer:                 issuer,
	}
}

// GenerateAccessToken generates a new access token
func (j *jwtServiceImpl) GenerateAccessToken(userID uuid.UUID, profileID uuid.UUID, roles []string) (string, *model.JWTAccessClaims, error) {
	now := time.Now()
	expiresAt := now.Add(j.accessTokenExpiration)

	claims := &model.JWTAccessClaims{
		UserID:    userID,
		ProfileID: profileID,
		Roles:     roles,
		TokenType: "access",
		ExpiresAt: expiresAt.Unix(),
		IssuedAt:  now.Unix(),
	}

	// Create JWT claims
	jwtClaims := jwt.MapClaims{
		"user_id":    userID.String(),
		"profile_id": profileID.String(),
		"token_type": "access",
		"roles":      claims.Roles,
		"exp":        expiresAt.Unix(),
		"iat":        now.Unix(),
		"iss":        j.issuer,
	}

	// Create token
	token := jwt.NewWithClaims(jwt.SigningMethodHS256, jwtClaims)

	// Sign token with access secret key
	tokenString, err := token.SignedString(j.accessSecretKey)
	if err != nil {
		return "", nil, fmt.Errorf("failed to sign access token: %w", err)
	}

	return tokenString, claims, nil
}

// GenerateRefreshToken generates a new refresh token
func (j *jwtServiceImpl) GenerateRefreshToken(profileID uuid.UUID) (string, *model.JWTRefreshClaims, error) {
	now := time.Now()
	expiresAt := now.Add(j.refreshTokenExpiration)

	claims := &model.JWTRefreshClaims{
		ProfileID: profileID,
		TokenType: "refresh",
		ExpiresAt: expiresAt.Unix(),
		IssuedAt:  now.Unix(),
	}

	// Create JWT claims
	jwtClaims := jwt.MapClaims{
		"profile_id": claims.ProfileID.String(),
		"token_type": "refresh",
		"exp":        claims.ExpiresAt,
		"iat":        claims.IssuedAt,
		"iss":        j.issuer,
	}

	// Create token
	token := jwt.NewWithClaims(jwt.SigningMethodHS256, jwtClaims)

	// Sign token with refresh secret key
	tokenString, err := token.SignedString(j.refreshSecretKey)
	if err != nil {
		return "", nil, fmt.Errorf("failed to sign refresh token: %w", err)
	}

	return tokenString, claims, nil
}

// ValidateRefreshToken validates a refresh token
func (j *jwtServiceImpl) ValidateRefreshToken(tokenString string) (*model.JWTRefreshClaims, error) {
	token, err := jwt.Parse(tokenString, func(token *jwt.Token) (interface{}, error) {
		return j.refreshSecretKey, nil
	})

	if err != nil {
		return nil, fmt.Errorf("failed to parse token: %w", err)
	}

	claims, ok := token.Claims.(jwt.MapClaims)
	if !ok {
		return nil, errors.New("invalid token claims")
	}

	// Validate token type
	tokenType, ok := claims["token_type"].(string)
	if !ok || tokenType != "refresh" {
		return nil, errors.New("invalid token type")
	}

	// Validate and extract profile_id
	profileIDStr, ok := claims["profile_id"].(string)
	if !ok || profileIDStr == "" {
		return nil, errors.New("invalid profile_id in token")
	}
	profileID, err := uuid.Parse(profileIDStr)
	if err != nil {
		return nil, errors.New("invalid profile_id format in token")
	}

	// Validate and extract exp
	expFloat, ok := claims["exp"].(float64)
	if !ok {
		return nil, errors.New("invalid expiration time in token")
	}

	// Validate and extract iat
	iatFloat, ok := claims["iat"].(float64)
	if !ok {
		return nil, errors.New("invalid issued at time in token")
	}

	return &model.JWTRefreshClaims{
		ProfileID: profileID,
		TokenType: tokenType,
		ExpiresAt: int64(expFloat),
		IssuedAt:  int64(iatFloat),
	}, nil
}

// ValidateAccessToken validates an access token
func (j *jwtServiceImpl) ValidateAccessToken(tokenString string) (*model.JWTAccessClaims, error) {
	token, err := jwt.Parse(tokenString, func(token *jwt.Token) (interface{}, error) {
		if _, ok := token.Method.(*jwt.SigningMethodHMAC); !ok {
			return nil, fmt.Errorf("unexpected signing method: %v", token.Header["alg"])
		}
		return j.accessSecretKey, nil
	})

	if err != nil {
		return nil, fmt.Errorf("failed to parse token: %w", err)
	}

	claims, ok := token.Claims.(jwt.MapClaims)
	if !ok {
		return nil, errors.New("invalid token claims")
	}

	// Validate token type
	tokenType, ok := claims["token_type"].(string)
	if !ok || tokenType != "access" {
		return nil, errors.New("invalid token type")
	}

	// Validate and extract profile_id
	profileIDStr, ok := claims["profile_id"].(string)
	if !ok || profileIDStr == "" {
		return nil, errors.New("invalid profile_id in token")
	}
	profileID, err := uuid.Parse(profileIDStr)
	if err != nil {
		return nil, errors.New("invalid profile_id format in token")
	}

	// Validate and extract exp
	expFloat, ok := claims["exp"].(float64)
	if !ok {
		return nil, errors.New("invalid expiration time in token")
	}

	// Validate and extract iat
	iatFloat, ok := claims["iat"].(float64)
	if !ok {
		return nil, errors.New("invalid issued at time in token")
	}

	// Extract roles
	var roles []string
	if rolesInterface, ok := claims["roles"]; ok {
		if rolesArray, ok := rolesInterface.([]interface{}); ok {
			for _, roleInterface := range rolesArray {
				if role, ok := roleInterface.(string); ok {
					roles = append(roles, role)
				}
			}
		}
	}

	// Extract user_id if available
	var userID uuid.UUID
	if userIDStr, ok := claims["user_id"].(string); ok {
		if parsedUserID, err := uuid.Parse(userIDStr); err == nil {
			userID = parsedUserID
		}
	}

	return &model.JWTAccessClaims{
		UserID:    userID,
		ProfileID: profileID,
		Roles:     roles,
		TokenType: tokenType,
		ExpiresAt: int64(expFloat),
		IssuedAt:  int64(iatFloat),
	}, nil
}

// GetAccessTokenExpiration returns access token expiration duration
func (j *jwtServiceImpl) GetAccessTokenExpiration() time.Duration {
	return j.accessTokenExpiration
}

// GetRefreshTokenExpiration returns refresh token expiration duration
func (j *jwtServiceImpl) GetRefreshTokenExpiration() time.Duration {
	return j.refreshTokenExpiration
}
