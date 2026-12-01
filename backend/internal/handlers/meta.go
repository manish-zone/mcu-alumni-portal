package handlers

import (
	"database/sql"
	"encoding/json"
	"net/http"
	"strings"

	"mcu-alumni-backend/internal/models"
)

type MetaHandler struct {
	db *sql.DB
}

func NewMetaHandler(db *sql.DB) *MetaHandler {
	return &MetaHandler{db: db}
}

func (h *MetaHandler) GetCampuses(w http.ResponseWriter, r *http.Request) {
	rows, err := h.db.Query("SELECT id, code, name, hindi_name, address, is_active FROM campuses WHERE is_active = 1 ORDER BY id ASC")
	if err != nil {
		respondError(w, http.StatusInternalServerError, "Failed to load campuses")
		return
	}
	defer rows.Close()

	var list []models.Campus
	for rows.Next() {
		var c models.Campus
		var addr sql.NullString
		if err := rows.Scan(&c.ID, &c.Code, &c.Name, &c.HindiName, &addr, &c.IsActive); err == nil {
			if addr.Valid {
				c.Address = addr.String
			}
			list = append(list, c)
		}
	}
	if list == nil {
		list = []models.Campus{}
	}
	respondJSON(w, http.StatusOK, list)
}

func (h *MetaHandler) GetDepartments(w http.ResponseWriter, r *http.Request) {
	rows, err := h.db.Query("SELECT id, code, name, hindi_name, description FROM departments ORDER BY id ASC")
	if err != nil {
		respondError(w, http.StatusInternalServerError, "Failed to load departments")
		return
	}
	defer rows.Close()

	var list []models.Department
	for rows.Next() {
		var d models.Department
		var desc sql.NullString
		if err := rows.Scan(&d.ID, &d.Code, &d.Name, &d.HindiName, &desc); err == nil {
			if desc.Valid {
				d.Description = desc.String
			}
			list = append(list, d)
		}
	}
	if list == nil {
		list = []models.Department{}
	}
	respondJSON(w, http.StatusOK, list)
}

func (h *MetaHandler) GetStats(w http.ResponseWriter, r *http.Request) {
	var stats models.DashboardStats

	_ = h.db.QueryRow(`
		SELECT COUNT(*) FROM alumni_profiles p
		JOIN users u ON p.user_id = u.id
		WHERE u.is_active = 1 AND LOWER(COALESCE(u.role, '')) != 'admin'`).Scan(&stats.TotalAlumni)
	_ = h.db.QueryRow(`
		SELECT COUNT(*) FROM alumni_profiles p
		JOIN users u ON p.user_id = u.id
		WHERE u.is_active = 1 AND LOWER(COALESCE(u.role, '')) != 'admin' AND p.open_to_mentor = 1`).Scan(&stats.AvailableMentors)
	_ = h.db.QueryRow("SELECT COUNT(*) FROM events WHERE status IN ('upcoming', 'ongoing')").Scan(&stats.UpcomingEvents)
	_ = h.db.QueryRow("SELECT COUNT(*) FROM jobs WHERE status = 'active'").Scan(&stats.ActiveJobs)
	_ = h.db.QueryRow("SELECT COUNT(*) FROM campus_memories").Scan(&stats.CampusMemories)
	_ = h.db.QueryRow("SELECT COALESCE(SUM(raised_amount), 0) FROM giving_initiatives").Scan(&stats.TotalGivingRaised)

	respondJSON(w, http.StatusOK, stats)
}

// GetAllMeta returns all university metadata (campuses, departments, and stats) in a single response for GET /api/meta.
func (h *MetaHandler) GetAllMeta(w http.ResponseWriter, r *http.Request) {
	var stats models.DashboardStats
	_ = h.db.QueryRow(`
		SELECT COUNT(*) FROM alumni_profiles p
		JOIN users u ON p.user_id = u.id
		WHERE u.is_active = 1 AND LOWER(COALESCE(u.role, '')) != 'admin'`).Scan(&stats.TotalAlumni)
	_ = h.db.QueryRow(`
		SELECT COUNT(*) FROM alumni_profiles p
		JOIN users u ON p.user_id = u.id
		WHERE u.is_active = 1 AND LOWER(COALESCE(u.role, '')) != 'admin' AND p.open_to_mentor = 1`).Scan(&stats.AvailableMentors)
	_ = h.db.QueryRow("SELECT COUNT(*) FROM events WHERE status IN ('upcoming', 'ongoing')").Scan(&stats.UpcomingEvents)
	_ = h.db.QueryRow("SELECT COUNT(*) FROM jobs WHERE status = 'active'").Scan(&stats.ActiveJobs)
	_ = h.db.QueryRow("SELECT COUNT(*) FROM campus_memories").Scan(&stats.CampusMemories)
	_ = h.db.QueryRow("SELECT COALESCE(SUM(raised_amount), 0) FROM giving_initiatives").Scan(&stats.TotalGivingRaised)

	campuses := []models.Campus{}
	if cRows, err := h.db.Query("SELECT id, code, name, hindi_name, address, is_active FROM campuses WHERE is_active = 1 ORDER BY id ASC"); err == nil {
		defer cRows.Close()
		for cRows.Next() {
			var c models.Campus
			var addr sql.NullString
			if err := cRows.Scan(&c.ID, &c.Code, &c.Name, &c.HindiName, &addr, &c.IsActive); err == nil {
				if addr.Valid {
					c.Address = addr.String
				}
				campuses = append(campuses, c)
			}
		}
	}

	departments := []models.Department{}
	if dRows, err := h.db.Query("SELECT id, code, name, hindi_name, description FROM departments ORDER BY id ASC"); err == nil {
		defer dRows.Close()
		for dRows.Next() {
			var d models.Department
			var desc sql.NullString
			if err := dRows.Scan(&d.ID, &d.Code, &d.Name, &d.HindiName, &desc); err == nil {
				if desc.Valid {
					d.Description = desc.String
				}
				departments = append(departments, d)
			}
		}
	}

	respondJSON(w, http.StatusOK, map[string]interface{}{
		"microservice": "alumni-service",
		"module":       "meta",
		"stats":        stats,
		"campuses":     campuses,
		"departments":  departments,
	})
}

func defaultBroadcastConfig() map[string]interface{} {
	return map[string]interface{}{
		"enabled":              true,
		"badge":                "OFFICIAL NOTICE",
		"text_en":              "📢 Abhyuday 2026: 35th National Alumni Conclave Delegate RSVP Now Open",
		"text_hi":              "📢 अभ्युदय 2026: 35वां राष्ट्रीय पूर्व छात्र महाकुंभ पंजीयन प्रारंभ • सभागार, भोपाल",
		"achievement_enabled":  false,
		"achievement_badge":    "ALUMNI ACHIEVEMENT",
		"achievement_text_en":  "🟢 Live Network: 5000+ Verified Alumni across Global Media & Tech Enterprises",
		"achievement_text_hi":  "🟢 लाइव नेटवर्क: 5000+ सत्यापित पूर्व छात्र विश्वभर के मीडिया एवं IT संस्थानों में",
	}
}

func (h *MetaHandler) GetBroadcast(w http.ResponseWriter, r *http.Request) {
	var raw string
	err := h.db.QueryRow("SELECT setting_value FROM portal_settings WHERE setting_key = 'broadcast_notice'").Scan(&raw)
	if err == nil && strings.TrimSpace(raw) != "" {
		var cfg map[string]interface{}
		if json.Unmarshal([]byte(raw), &cfg) == nil {
			respondJSON(w, http.StatusOK, cfg)
			return
		}
	}
	respondJSON(w, http.StatusOK, defaultBroadcastConfig())
}

func (h *MetaHandler) UpdateBroadcast(w http.ResponseWriter, r *http.Request) {
	if !isAdminUser(h.db, r) {
		respondError(w, http.StatusForbidden, "Admin privileges required")
		return
	}
	var payload map[string]interface{}
	if err := json.NewDecoder(r.Body).Decode(&payload); err != nil {
		respondError(w, http.StatusBadRequest, "Invalid JSON payload")
		return
	}
	encoded, err := json.Marshal(payload)
	if err != nil {
		respondError(w, http.StatusBadRequest, "Failed to encode broadcast notice")
		return
	}
	_, err = h.db.Exec(`
		INSERT INTO portal_settings (setting_key, setting_value)
		VALUES ('broadcast_notice', ?)
		ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value)`, string(encoded))
	if err != nil {
		respondError(w, http.StatusInternalServerError, "Failed to save broadcast notice")
		return
	}
	respondJSON(w, http.StatusOK, map[string]interface{}{
		"success": true,
		"message": "Portal broadcast notice updated live!",
		"config":  payload,
	})
}
