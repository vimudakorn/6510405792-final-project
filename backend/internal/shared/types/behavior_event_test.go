package types

import "testing"

func TestGetBehaviorEventConfig_NewTimeoutCodes(t *testing.T) {
	customerCfg := GetBehaviorEventConfig(BehaviorEventCodeCustomerPickupLate)
	if customerCfg == nil {
		t.Fatalf("expected config for %q", BehaviorEventCodeCustomerPickupLate)
	}
	if customerCfg.TargetRole != RoleTypeUser || customerCfg.ScoreDelta != -5 {
		t.Fatalf("unexpected customer_pickup_late config: role=%v delta=%d", customerCfg.TargetRole, customerCfg.ScoreDelta)
	}

	riderCfg := GetBehaviorEventConfig(BehaviorEventCodeRiderDeliveryLate)
	if riderCfg == nil {
		t.Fatalf("expected config for %q", BehaviorEventCodeRiderDeliveryLate)
	}
	if riderCfg.TargetRole != RoleTypeRider || riderCfg.ScoreDelta != -5 {
		t.Fatalf("unexpected rider_delivery_late config: role=%v delta=%d", riderCfg.TargetRole, riderCfg.ScoreDelta)
	}
}

func TestGetBehaviorEventDisplay_NewTimeoutCodes(t *testing.T) {
	if GetBehaviorEventTitle(BehaviorEventCodeCustomerPickupLate) == behaviorEventUnknownTitle {
		t.Fatalf("expected title for %q", BehaviorEventCodeCustomerPickupLate)
	}
	if GetBehaviorEventDescription(BehaviorEventCodeCustomerPickupLate) == "" {
		t.Fatalf("expected description for %q", BehaviorEventCodeCustomerPickupLate)
	}
	if GetBehaviorEventTitle(BehaviorEventCodeRiderDeliveryLate) == behaviorEventUnknownTitle {
		t.Fatalf("expected title for %q", BehaviorEventCodeRiderDeliveryLate)
	}
	if GetBehaviorEventDescription(BehaviorEventCodeRiderDeliveryLate) == "" {
		t.Fatalf("expected description for %q", BehaviorEventCodeRiderDeliveryLate)
	}
}
