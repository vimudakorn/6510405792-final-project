package utils

import "time"

// BangkokLocation returns Asia/Bangkok (ICT, UTC+7). If zone data is missing, uses a fixed GMT+7 offset.
func BangkokLocation() *time.Location {
	loc, err := time.LoadLocation("Asia/Bangkok")
	if err != nil {
		return time.FixedZone("GMT+7", 7*60*60)
	}
	return loc
}

// DayRangeBangkok returns [start, end) as absolute instants for the calendar date of ref in GMT+7 (Asia/Bangkok).
func DayRangeBangkok(ref time.Time) (start time.Time, end time.Time) {
	loc := BangkokLocation()
	t := ref.In(loc)
	start = time.Date(t.Year(), t.Month(), t.Day(), 0, 0, 0, 0, loc)
	end = start.Add(24 * time.Hour)
	return start, end
}
