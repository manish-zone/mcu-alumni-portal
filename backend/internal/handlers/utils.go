package handlers

import (
	"database/sql"
	"encoding/json"
	"fmt"
	"net/http"
	"strings"
	"time"

	"mcu-alumni-backend/internal/middleware"
)

func respondJSON(w http.ResponseWriter, status int, payload interface{}) {
	response, err := json.MarshalIndent(payload, "", "  ")
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		w.Write([]byte(`{"error":"Failed to encode JSON response"}`))
		return
	}
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(status)
	w.Write(response)
}

func respondError(w http.ResponseWriter, status int, message string) {
	respondJSON(w, status, map[string]string{"error": message})
}

func isAdminUser(db *sql.DB, r *http.Request) bool {
	if roleVal := r.Context().Value(middleware.RoleKey); roleVal != nil {
		if strings.EqualFold(fmt.Sprint(roleVal), "admin") {
			return true
		}
	}
	if uidVal := r.Context().Value(middleware.UserIDKey); uidVal != nil && db != nil {
		var role string
		if err := db.QueryRow("SELECT role FROM users WHERE id = ?", uidVal).Scan(&role); err == nil {
			return strings.EqualFold(role, "admin")
		}
	}
	return false
}

func generateSlug(title string) string {
	lower := strings.ToLower(strings.TrimSpace(title))
	var b strings.Builder
	prevDash := false
	for _, r := range lower {
		if (r >= 'a' && r <= 'z') || (r >= '0' && r <= '9') {
			b.WriteRune(r)
			prevDash = false
		} else if !prevDash {
			b.WriteByte('-')
			prevDash = true
		}
	}
	clean := strings.Trim(b.String(), "-")
	if clean == "" {
		clean = "mcu-item"
	}
	return fmt.Sprintf("%s-%d", clean, time.Now().Unix()%1000000)
}
