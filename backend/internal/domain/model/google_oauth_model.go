package model

type GoogleUserInfo struct {
	ID            string  `json:"sub"`
	Email         string  `json:"email"`
	VerifiedEmail bool    `json:"email_verified"`
	Picture       string  `json:"picture"`
	Name          string  `json:"name"`
	GivenName     *string `json:"given_name"`
	FamilyName    *string `json:"family_name"`
}
