package handlers

import (
	"database/sql"
	"encoding/json"
	"net/http"
	"strconv"
	"strings"

	"mcu-alumni-backend/internal/models"

	"github.com/go-chi/chi/v5"
)

type MemoryHandler struct {
	db *sql.DB
}

func NewMemoryHandler(db *sql.DB) *MemoryHandler {
	return &MemoryHandler{db: db}
}

func (h *MemoryHandler) List(w http.ResponseWriter, r *http.Request) {
	category := strings.TrimSpace(strings.ToLower(r.URL.Query().Get("category")))

	query := `
		SELECT m.id, m.slug, m.title, m.hindi_title, m.category, m.academic_year,
		       m.campus_id, COALESCE(c.name, 'Bhopal') AS campus_name,
		       m.description, m.hindi_description, m.image_url, m.fallback_image_url,
		       m.credit, m.display_order, m.created_at
		FROM campus_memories m
		LEFT JOIN campuses c ON m.campus_id = c.id`

	var conditions []string
	var args []interface{}

	if category != "" && category != "all" {
		conditions = append(conditions, "m.category = ?")
		args = append(args, category)
	}

	if len(conditions) > 0 {
		query += " WHERE " + strings.Join(conditions, " AND ")
	}

	query += " ORDER BY m.display_order ASC, m.id ASC"

	rows, err := h.db.Query(query, args...)
	if err != nil {
		respondError(w, http.StatusInternalServerError, "Failed to retrieve memories")
		return
	}
	defer rows.Close()

	var list []models.CampusMemory
	for rows.Next() {
		var m models.CampusMemory
		var campusID sql.NullInt32
		var campusName, hindiDesc, fallbackImg, credit sql.NullString

		err := rows.Scan(
			&m.ID, &m.Slug, &m.Title, &m.HindiTitle, &m.Category, &m.AcademicYear,
			&campusID, &campusName, &m.Description, &hindiDesc,
			&m.ImageURL, &fallbackImg, &credit, &m.DisplayOrder, &m.CreatedAt,
		)
		if err != nil {
			continue
		}

		if campusID.Valid {
			cid := uint(campusID.Int32)
			m.CampusID = &cid
		}
		if campusName.Valid {
			m.CampusName = &campusName.String
		}
		if hindiDesc.Valid {
			m.HindiDescription = &hindiDesc.String
		}
		if fallbackImg.Valid {
			m.FallbackImageURL = &fallbackImg.String
		}
		if credit.Valid {
			m.Credit = &credit.String
		}

		list = append(list, m)
	}

	if list == nil {
		list = []models.CampusMemory{}
	}
	respondJSON(w, http.StatusOK, list)
}

func (h *MemoryHandler) Create(w http.ResponseWriter, r *http.Request) {
	if !isAdminUser(h.db, r) {
		respondError(w, http.StatusForbidden, "Admin privileges required")
		return
	}
	var req struct {
		Title        string `json:"title"`
		HindiTitle   string `json:"hindi_title"`
		Category     string `json:"category"`
		AcademicYear string `json:"academic_year"`
		Description  string `json:"description"`
		ImageURL     string `json:"image_url"`
		Credit       string `json:"credit"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		respondError(w, http.StatusBadRequest, "Invalid JSON payload")
		return
	}
	if strings.TrimSpace(req.Title) == "" || strings.TrimSpace(req.ImageURL) == "" {
		respondError(w, http.StatusBadRequest, "Title and image are required")
		return
	}
	if strings.TrimSpace(req.HindiTitle) == "" {
		req.HindiTitle = req.Title
	}
	if strings.TrimSpace(req.Category) == "" {
		req.Category = "Computer Department"
	}
	if strings.TrimSpace(req.AcademicYear) == "" {
		req.AcademicYear = "2026"
	}
	if strings.TrimSpace(req.Credit) == "" {
		req.Credit = "MCU Official Archive"
	}
	slug := generateSlug(req.Title)
	res, err := h.db.Exec(`
		INSERT INTO campus_memories (slug, title, hindi_title, category, academic_year, campus_id, description, image_url, credit, display_order)
		VALUES (?, ?, ?, ?, ?, 1, ?, ?, ?, 0)`,
		slug, req.Title, req.HindiTitle, req.Category, req.AcademicYear, req.Description, req.ImageURL, req.Credit)
	if err != nil {
		respondError(w, http.StatusInternalServerError, "Failed to save campus memory")
		return
	}
	id, _ := res.LastInsertId()
	respondJSON(w, http.StatusCreated, map[string]interface{}{
		"success": true,
		"id":      id,
		"message": "Campus memory uploaded to archive!",
	})
}

func (h *MemoryHandler) Delete(w http.ResponseWriter, r *http.Request) {
	if !isAdminUser(h.db, r) {
		respondError(w, http.StatusForbidden, "Admin privileges required")
		return
	}
	id, err := strconv.Atoi(chi.URLParam(r, "id"))
	if err != nil || id <= 0 {
		respondError(w, http.StatusBadRequest, "Invalid memory ID")
		return
	}
	if _, err := h.db.Exec("DELETE FROM campus_memories WHERE id = ?", id); err != nil {
		respondError(w, http.StatusInternalServerError, "Failed to delete memory")
		return
	}
	respondJSON(w, http.StatusOK, map[string]interface{}{
		"success": true,
		"id":      id,
		"message": "Campus memory removed.",
	})
}
