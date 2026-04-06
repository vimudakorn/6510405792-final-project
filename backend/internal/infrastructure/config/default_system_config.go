package config

type DefaultSystemConfig struct {
	AdminUsername string
	AdminPassword string
}

func LoadDefaultSystemConfig() DefaultSystemConfig {
	return DefaultSystemConfig{
		AdminUsername: getEnv("DEFAULT_ADMIN_USERNAME", "admin@admin.com"),
		AdminPassword: getEnv("DEFAULT_ADMIN_PASSWORD", "secret123"),
	}
}
