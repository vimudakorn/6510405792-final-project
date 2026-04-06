package constants

// Locals key types to avoid collisions
type localsKey string

const (
	ProfileIDLocalKey     localsKey = "profile_id"
	RefreshClaimsLocalKey localsKey = "refresh_claims"
	RefreshTokenLocalKey  localsKey = "refresh_token"
	RolesLocalKey         localsKey = "roles"
	// EmployeeIDLocalKey    localsKey = "employee_id"
	// UsernameLocalKey      localsKey = "username"
	// CompanyIDLocalKey     localsKey = "company_id"
)
