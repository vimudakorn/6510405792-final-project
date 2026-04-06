package service

import (
	"crypto/rand"
	"crypto/subtle"
	"encoding/base64"
	"errors"
	"fmt"
	"strings"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/config"
	"golang.org/x/crypto/argon2"
)

type argonServiceImpl struct {
	argonCgf config.Argon2Config
}

// argon2Params holds Argon2 parameters
type argon2Params struct {
	memory  uint32
	time    uint32
	threads uint8
	keyLen  uint32
}

func NewArgonServiceImpl() service.ArgonService {
	return &argonServiceImpl{
		argonCgf: config.LoadArgon2Config(),
	}
}

func (s *argonServiceImpl) HashPassword(password string) (string, error) {
	// Generate a random salt
	salt := make([]byte, s.argonCgf.SaltLength)
	if _, err := rand.Read(salt); err != nil {
		return "", fmt.Errorf("failed to generate salt: %w", err)
	}

	// Hash the password using configured parameters
	hash := argon2.IDKey(
		[]byte(password),
		salt,
		s.argonCgf.Iterations,
		s.argonCgf.Memory,
		s.argonCgf.Parallelism,
		s.argonCgf.KeyLength,
	)

	// Encode salt and hash to base64
	saltB64 := base64.RawStdEncoding.EncodeToString(salt)
	hashB64 := base64.RawStdEncoding.EncodeToString(hash)

	// Format: $argon2id$v=19$m=<mem>,t=<iter>,p=<par>$<salt>$<hash>
	encoded := fmt.Sprintf("$argon2id$v=19$m=%d,t=%d,p=%d$%s$%s",
		s.argonCgf.Memory, s.argonCgf.Iterations, s.argonCgf.Parallelism, saltB64, hashB64)

	return encoded, nil
}

func (s *argonServiceImpl) VerifyPassword(password, encodedHash string) (bool, error) {
	// Parse the encoded hash
	salt, hash, params, err := parseArgon2Hash(encodedHash)
	if err != nil {
		return false, fmt.Errorf("failed to parse hash: %w", err)
	}

	// Hash the password with the same parameters
	computedHash := argon2.IDKey([]byte(password), salt, params.time, params.memory, params.threads, params.keyLen)

	// Compare hashes using constant-time comparison
	return subtle.ConstantTimeCompare(hash, computedHash) == 1, nil
}

// parseArgon2Hash parses an Argon2 encoded hash string
func parseArgon2Hash(encodedHash string) (salt, hash []byte, params *argon2Params, err error) {
	// Expected format: $argon2id$v=19$m=65536,t=1,p=4$salt$hash
	parts := strings.Split(encodedHash, "$")
	if len(parts) != 6 {
		return nil, nil, nil, errors.New("invalid hash format")
	}

	// Check algorithm
	if parts[1] != "argon2id" {
		return nil, nil, nil, errors.New("unsupported algorithm")
	}

	// Check version
	if parts[2] != "v=19" {
		return nil, nil, nil, errors.New("unsupported version")
	}

	// Parse parameters
	params = &argon2Params{}
	paramStr := parts[3]
	_, err = fmt.Sscanf(paramStr, "m=%d,t=%d,p=%d", &params.memory, &params.time, &params.threads)
	if err != nil {
		return nil, nil, nil, fmt.Errorf("failed to parse parameters: %w", err)
	}

	// Decode salt
	salt, err = base64.RawStdEncoding.DecodeString(parts[4])
	if err != nil {
		return nil, nil, nil, fmt.Errorf("failed to decode salt: %w", err)
	}

	// Decode hash
	hash, err = base64.RawStdEncoding.DecodeString(parts[5])
	if err != nil {
		return nil, nil, nil, fmt.Errorf("failed to decode hash: %w", err)
	}

	params.keyLen = uint32(len(hash))

	return salt, hash, params, nil
}
