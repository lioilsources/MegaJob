// Package contacts defines the roles of a job's customer contacts and which
// events reach each role by default (C4).
package contacts

// Roles of a customer contact.
const (
	Manager  = "manager"  // approves and pays
	Resident = "resident" // is on site
	Trusted  = "trusted"  // co-approves changes
)

// Events a contact can be notified about.
const (
	Presence     = "presence"      // arrivals and departures on site
	DailySummary = "daily_summary" // summary after check-out (A9)
	Approvals    = "approvals"     // decisions that wait for the customer
)

// Valid reports whether role is a contact role.
func Valid(role string) bool {
	return role == Manager || role == Resident || role == Trusted
}

// Defaults returns the notification settings a new contact gets. Everybody
// sees the diary and the outline; only the alerts differ by role.
func Defaults(role string) map[string]bool {
	return map[string]bool{
		Presence:     role == Resident,
		DailySummary: true,
		Approvals:    role == Manager || role == Trusted,
	}
}
