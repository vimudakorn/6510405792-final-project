package constants

import "time"

// Order/job-offer timeouts and limits
const (
	// Job offer: how long each batch of riders has to accept (seconds)
	JobOfferTimeoutSec = 60
	// Job offer: send to 1 rider at a time (sequential)
	JobOfferTopN = 1
	// Finding: cancel order if no rider accepts within this duration
	MaxFindingDuration = 10 * time.Minute
	// Pending: cancel order if store does not accept within this duration
	PendingAcceptTimeoutDuration = 10 * time.Minute
)
