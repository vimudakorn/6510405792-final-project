package config

// Argon2Config holds the configuration parameters for the Argon2 hashing algorithm
type Argon2Config struct {
	Memory      uint32
	Iterations  uint32
	Parallelism uint8
	SaltLength  uint32
	KeyLength   uint32
}

// LoadArgon2Config loads the Argon2 configuration
func LoadArgon2Config() Argon2Config {
	return Argon2Config{
		Memory:      uint32(getIntEnv("ARGON2_MEMORY", 64*1024)), // 64 MB
		Iterations:  uint32(getIntEnv("ARGON2_ITERATIONS", 3)),   // 3 iterations
		Parallelism: uint8(getIntEnv("ARGON2_PARALLELISM", 2)),   // 2 threads
		SaltLength:  uint32(getIntEnv("ARGON2_SALT_LENGTH", 16)), // 16 bytes
		KeyLength:   uint32(getIntEnv("ARGON2_KEY_LENGTH", 32)),  // 32 bytes
	}
}
