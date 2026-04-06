package service

// type argon2Params struct {
// 	memory  uint32
// 	time    uint32
// 	threads uint8
// 	keyLen  uint32
// }

// Argon2Service defines the interface for Password hash operations
type ArgonService interface {
	HashPassword(password string) (string, error)
	VerifyPassword(password, encodedHash string) (bool, error)
	// parseArgon2Hash(encodedHash string) (salt, hash []byte, params *interface{}, err error)
	// GenerateRandomPassword(length int) (string, error)
}
