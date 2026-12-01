package handlers

import (
	"database/sql"
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"strconv"
	"strings"

	"mcu-alumni-backend/internal/models"

	"github.com/go-chi/chi/v5"
	"golang.org/x/crypto/bcrypt"
)

type AlumniHandler struct {
	db *sql.DB
}

func NewAlumniHandler(db *sql.DB) *AlumniHandler {
	return &AlumniHandler{db: db}
}

func (h *AlumniHandler) ListAlumni(w http.ResponseWriter, r *http.Request) {
	q := r.URL.Query()
	search := strings.TrimSpace(q.Get("search"))
	batchStr := strings.TrimSpace(q.Get("batch"))
	deptStr := strings.TrimSpace(q.Get("department_id"))
	campusStr := strings.TrimSpace(q.Get("campus_id"))
	mentorOnly := q.Get("mentorship") == "true"

	baseQuery := `
		SELECT p.id, p.user_id, p.enrollment_no,
		       COALESCE(p.first_name, '') AS first_name,
		       COALESCE(p.last_name, '') AS last_name,
		       p.hindi_name,
		       u.email,
		       COALESCE(p.batch_year, 2024) AS batch_year,
		       COALESCE(p.degree, 'Graduate Degree') AS degree,
		       COALESCE(p.department_id, 1) AS department_id,
		       COALESCE(d.name, 'Journalism & Mass Comm') AS department_name,
		       COALESCE(p.campus_id, 1) AS campus_id,
		       COALESCE(c.name, 'Bhopal (Main Campus)') AS campus_name,
		       COALESCE(p.current_role, 'Media Professional') AS current_role,
		       COALESCE(p.company, 'MCU Alumnus') AS company,
		       COALESCE(p.location, 'Bhopal, MP') AS location,
		       COALESCE(p.bio, '') AS bio,
		       COALESCE(p.avatar_url, '') AS avatar_url,
		       p.linkedin_url, p.twitter_url, p.portfolio_url, p.open_to_mentor, u.is_verified, u.role, p.created_at
		FROM alumni_profiles p
		JOIN users u ON p.user_id = u.id
		LEFT JOIN departments d ON p.department_id = d.id
		LEFT JOIN campuses c ON p.campus_id = c.id
		WHERE u.is_active = 1
		  AND LOWER(COALESCE(u.role, '')) != 'admin'
		  AND LOWER(u.email) NOT IN ('admin@mcu.ac.in', 'registrar@mcu.ac.in', 'vc@mcu.ac.in')`

	var conditions []string
	var args []interface{}

	if search != "" {
		conditions = append(conditions, "(p.first_name LIKE ? OR p.last_name LIKE ? OR p.company LIKE ? OR p.current_role LIKE ? OR p.location LIKE ? OR p.degree LIKE ?)")
		s := "%" + search + "%"
		args = append(args, s, s, s, s, s, s)
	}

	if batchStr != "" {
		if batch, err := strconv.Atoi(batchStr); err == nil && batch > 0 {
			conditions = append(conditions, "p.batch_year = ?")
			args = append(args, batch)
		}
	}

	if deptStr != "" {
		if deptID, err := strconv.Atoi(deptStr); err == nil && deptID > 0 {
			conditions = append(conditions, "p.department_id = ?")
			args = append(args, deptID)
		}
	}

	if campusStr != "" {
		if campusID, err := strconv.Atoi(campusStr); err == nil && campusID > 0 {
			conditions = append(conditions, "p.campus_id = ?")
			args = append(args, campusID)
		}
	}

	if mentorOnly {
		conditions = append(conditions, "p.open_to_mentor = 1")
	}

	if len(conditions) > 0 {
		baseQuery += " AND " + strings.Join(conditions, " AND ")
	}

	baseQuery += " ORDER BY p.id DESC LIMIT 100"

	rows, err := h.db.Query(baseQuery, args...)
	if err != nil {
		respondError(w, http.StatusInternalServerError, fmt.Sprintf("Query execution failed: %v", err))
		return
	}
	defer rows.Close()

	var list []models.AlumniProfile
	var profileIDs []string

	for rows.Next() {
		var a models.AlumniProfile
		var enrollment, hindiName, linkedin, twitter, portfolio sql.NullString
		var openMentor sql.NullBool
		var deptID, campusID sql.NullInt64
		var batchYear sql.NullInt64
		var firstName, lastName, degree, role, company, loc, bio, avatar sql.NullString

		err := rows.Scan(
			&a.ID, &a.UserID, &enrollment, &firstName, &lastName, &hindiName,
			&a.Email, &batchYear, &degree, &deptID, &a.DepartmentName,
			&campusID, &a.CampusName, &role, &company,
			&loc, &bio, &avatar,
			&linkedin, &twitter, &portfolio, &openMentor, &a.IsVerified, &a.AccountRole, &a.CreatedAt,
		)
		if err != nil {
			log.Printf("⚠️ Error scanning alumni profile row: %v", err)
			continue
		}

		if firstName.Valid {
			a.FirstName = firstName.String
		}
		if lastName.Valid {
			a.LastName = lastName.String
		}
		a.FullName = strings.TrimSpace(a.FirstName + " " + a.LastName)
		if a.FullName == "" {
			a.FullName = a.Email
		}
		a.Name = a.FullName

		if batchYear.Valid && batchYear.Int64 > 0 {
			a.BatchYear = int(batchYear.Int64)
		} else {
			a.BatchYear = 2024
		}
		a.Batch = a.BatchYear

		if degree.Valid && degree.String != "" {
			a.Degree = degree.String
		} else {
			a.Degree = "Graduate Degree"
		}

		if deptID.Valid && deptID.Int64 > 0 {
			a.DepartmentID = uint(deptID.Int64)
		} else {
			a.DepartmentID = 1
		}
		if a.DepartmentName == "" {
			a.DepartmentName = "Journalism & Mass Comm"
		}
		a.Department = a.DepartmentName

		if campusID.Valid && campusID.Int64 > 0 {
			a.CampusID = uint(campusID.Int64)
		} else {
			a.CampusID = 1
		}
		if a.CampusName == "" {
			a.CampusName = "Bhopal (Main Campus)"
		}
		a.Campus = a.CampusName

		if role.Valid && role.String != "" {
			a.CurrentRole = role.String
		} else {
			a.CurrentRole = "Media Professional"
		}
		a.Role = a.CurrentRole

		if company.Valid && company.String != "" {
			a.Company = company.String
		} else {
			a.Company = "MCU Alumnus"
		}

		if loc.Valid && loc.String != "" {
			a.Location = loc.String
		} else {
			a.Location = "Bhopal, MP"
		}

		if bio.Valid {
			a.Bio = bio.String
		}
		if avatar.Valid {
			a.AvatarURL = avatar.String
			a.Avatar = a.AvatarURL
		}

		if enrollment.Valid {
			a.EnrollmentNo = &enrollment.String
		}
		if hindiName.Valid {
			a.HindiName = &hindiName.String
			a.HindiNameAlt = a.HindiName
		}
		if linkedin.Valid {
			a.LinkedInURL = &linkedin.String
			a.LinkedIn = a.LinkedInURL
		}
		if twitter.Valid {
			a.TwitterURL = &twitter.String
		}
		if portfolio.Valid {
			a.PortfolioURL = &portfolio.String
		}
		if openMentor.Valid {
			a.OpenToMentor = openMentor.Bool
			a.OpenMentor = a.OpenToMentor
		}

		a.Skills = []string{}
		list = append(list, a)
		profileIDs = append(profileIDs, strconv.Itoa(int(a.ID)))
	}

	// Fetch skills
	if len(profileIDs) > 0 {
		skillQuery := fmt.Sprintf(`
			SELECT als.alumni_id, s.name
			FROM alumni_skills als
			JOIN skills s ON als.skill_id = s.id
			WHERE als.alumni_id IN (%s)`, strings.Join(profileIDs, ","))

		skillRows, err := h.db.Query(skillQuery)
		if err == nil {
			defer skillRows.Close()
			skillMap := make(map[uint][]string)
			for skillRows.Next() {
				var aID uint
				var sName string
				if err := skillRows.Scan(&aID, &sName); err == nil {
					skillMap[aID] = append(skillMap[aID], sName)
				}
			}
			for i := range list {
				if skills, exists := skillMap[list[i].ID]; exists {
					list[i].Skills = skills
				}
			}
		}
	}

	if list == nil {
		list = []models.AlumniProfile{}
	}
	respondJSON(w, http.StatusOK, list)
}

func (h *AlumniHandler) GetAlumniByID(w http.ResponseWriter, r *http.Request) {
	idStr := chi.URLParam(r, "id")
	id, err := strconv.Atoi(idStr)
	if err != nil {
		respondError(w, http.StatusBadRequest, "Invalid alumni ID")
		return
	}

	query := `
		SELECT p.id, p.user_id, p.enrollment_no,
		       COALESCE(p.first_name, '') AS first_name,
		       COALESCE(p.last_name, '') AS last_name,
		       p.hindi_name,
		       u.email,
		       COALESCE(p.batch_year, 2024) AS batch_year,
		       COALESCE(p.degree, 'Graduate Degree') AS degree,
		       COALESCE(p.department_id, 1) AS department_id,
		       COALESCE(d.name, 'Journalism & Mass Comm') AS department_name,
		       COALESCE(p.campus_id, 1) AS campus_id,
		       COALESCE(c.name, 'Bhopal (Main Campus)') AS campus_name,
		       COALESCE(p.current_role, 'Media Professional') AS current_role,
		       COALESCE(p.company, 'MCU Alumnus') AS company,
		       COALESCE(p.location, 'Bhopal, MP') AS location,
		       COALESCE(p.bio, '') AS bio,
		       COALESCE(p.avatar_url, '') AS avatar_url,
		       p.linkedin_url, p.twitter_url, p.portfolio_url, p.open_to_mentor, u.is_verified, u.role, p.created_at
		FROM alumni_profiles p
		JOIN users u ON p.user_id = u.id
		LEFT JOIN departments d ON p.department_id = d.id
		LEFT JOIN campuses c ON p.campus_id = c.id
		WHERE p.id = ? AND u.is_active = 1
		  AND LOWER(COALESCE(u.role, '')) != 'admin'
		  AND LOWER(u.email) NOT IN ('admin@mcu.ac.in', 'registrar@mcu.ac.in', 'vc@mcu.ac.in')`

	var a models.AlumniProfile
	var enrollment, hindiName, linkedin, twitter, portfolio sql.NullString
	var openMentor sql.NullBool
	var deptID, campusID sql.NullInt64
	var batchYear sql.NullInt64
	var firstName, lastName, degree, role, company, loc, bio, avatar sql.NullString

	err = h.db.QueryRow(query, id).Scan(
		&a.ID, &a.UserID, &enrollment, &firstName, &lastName, &hindiName,
		&a.Email, &batchYear, &degree, &deptID, &a.DepartmentName,
		&campusID, &a.CampusName, &role, &company,
		&loc, &bio, &avatar,
		&linkedin, &twitter, &portfolio, &openMentor, &a.IsVerified, &a.AccountRole, &a.CreatedAt,
	)
	if err == sql.ErrNoRows {
		respondError(w, http.StatusNotFound, "Alumni profile not found")
		return
	} else if err != nil {
		respondError(w, http.StatusInternalServerError, "Database error")
		return
	}

	if firstName.Valid {
		a.FirstName = firstName.String
	}
	if lastName.Valid {
		a.LastName = lastName.String
	}
	a.FullName = strings.TrimSpace(a.FirstName + " " + a.LastName)
	if a.FullName == "" {
		a.FullName = a.Email
	}
	a.Name = a.FullName

	if batchYear.Valid && batchYear.Int64 > 0 {
		a.BatchYear = int(batchYear.Int64)
	} else {
		a.BatchYear = 2024
	}
	a.Batch = a.BatchYear

	if degree.Valid && degree.String != "" {
		a.Degree = degree.String
	} else {
		a.Degree = "Graduate Degree"
	}

	if deptID.Valid && deptID.Int64 > 0 {
		a.DepartmentID = uint(deptID.Int64)
	} else {
		a.DepartmentID = 1
	}
	if a.DepartmentName == "" {
		a.DepartmentName = "Journalism & Mass Comm"
	}
	a.Department = a.DepartmentName

	if campusID.Valid && campusID.Int64 > 0 {
		a.CampusID = uint(campusID.Int64)
	} else {
		a.CampusID = 1
	}
	if a.CampusName == "" {
		a.CampusName = "Bhopal (Main Campus)"
	}
	a.Campus = a.CampusName

	if role.Valid && role.String != "" {
		a.CurrentRole = role.String
	} else {
		a.CurrentRole = "Media Professional"
	}
	a.Role = a.CurrentRole

	if company.Valid && company.String != "" {
		a.Company = company.String
	} else {
		a.Company = "MCU Alumnus"
	}

	if loc.Valid && loc.String != "" {
		a.Location = loc.String
	} else {
		a.Location = "Bhopal, MP"
	}

	if bio.Valid {
		a.Bio = bio.String
	}
	if avatar.Valid {
		a.AvatarURL = avatar.String
		a.Avatar = a.AvatarURL
	}

	if enrollment.Valid {
		a.EnrollmentNo = &enrollment.String
	}
	if hindiName.Valid {
		a.HindiName = &hindiName.String
		a.HindiNameAlt = a.HindiName
	}
	if linkedin.Valid {
		a.LinkedInURL = &linkedin.String
		a.LinkedIn = a.LinkedInURL
	}
	if twitter.Valid {
		a.TwitterURL = &twitter.String
	}
	if portfolio.Valid {
		a.PortfolioURL = &portfolio.String
	}
	if openMentor.Valid {
		a.OpenToMentor = openMentor.Bool
		a.OpenMentor = a.OpenToMentor
	}

	// Fetch skills
	a.Skills = []string{}
	sRows, err := h.db.Query(`
		SELECT s.name FROM alumni_skills als
		JOIN skills s ON als.skill_id = s.id
		WHERE als.alumni_id = ?`, a.ID)
	if err == nil {
		defer sRows.Close()
		for sRows.Next() {
			var s string
			if err := sRows.Scan(&s); err == nil {
				a.Skills = append(a.Skills, s)
			}
		}
	}

	respondJSON(w, http.StatusOK, a)
}

func (h *AlumniHandler) CreateByAdmin(w http.ResponseWriter, r *http.Request) {
	if !isAdminUser(h.db, r) {
		respondError(w, http.StatusForbidden, "Admin privileges required")
		return
	}
	var req struct {
		Name         string `json:"name"`
		FirstName    string `json:"first_name"`
		LastName     string `json:"last_name"`
		Email        string `json:"email"`
		Role         string `json:"role"`
		BatchYear    int    `json:"batch_year"`
		Degree       string `json:"degree"`
		Department   string `json:"department"`
		Campus       string `json:"campus"`
		CurrentRole  string `json:"current_role"`
		Company      string `json:"company"`
		Location     string `json:"location"`
		OpenToMentor bool   `json:"open_to_mentor"`
		IsVerified   *bool  `json:"is_verified"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		respondError(w, http.StatusBadRequest, "Invalid JSON payload")
		return
	}

	email := strings.TrimSpace(strings.ToLower(req.Email))
	if email == "" || (strings.TrimSpace(req.Name) == "" && strings.TrimSpace(req.FirstName) == "") {
		respondError(w, http.StatusBadRequest, "Name and email are required")
		return
	}

	var exists int
	_ = h.db.QueryRow("SELECT COUNT(*) FROM users WHERE email = ?", email).Scan(&exists)
	if exists > 0 {
		respondError(w, http.StatusConflict, "An account with this email already exists")
		return
	}

	firstName := strings.TrimSpace(req.FirstName)
	lastName := strings.TrimSpace(req.LastName)
	if firstName == "" {
		parts := strings.SplitN(strings.TrimSpace(req.Name), " ", 2)
		firstName = parts[0]
		if len(parts) > 1 {
			lastName = parts[1]
		}
	}

	role := strings.TrimSpace(strings.ToLower(req.Role))
	if role != "student" {
		role = "alumni"
	}
	isVerified := true
	if req.IsVerified != nil {
		isVerified = *req.IsVerified
	}
	batch := req.BatchYear
	if batch <= 1980 {
		batch = 2024
	}
	degree := strings.TrimSpace(req.Degree)
	if degree == "" {
		degree = "Master of Computer Applications (MCA)"
	}
	deptID := uint(6)
	if strings.Contains(strings.ToLower(degree+" "+req.Department), "bca") {
		deptID = 5
	}
	currentRole := strings.TrimSpace(req.CurrentRole)
	if currentRole == "" {
		if role == "student" {
			currentRole = "Student"
		} else {
			currentRole = "Software Engineer"
		}
	}
	company := strings.TrimSpace(req.Company)
	if company == "" {
		if role == "student" {
			company = "MCU Bhopal (Current Student)"
		} else {
			company = "MCU Alumnus"
		}
	}
	location := strings.TrimSpace(req.Location)
	if location == "" {
		location = "Bhopal, MP"
	}

	hash, _ := bcrypt.GenerateFromPassword([]byte("McuMember@2026"), bcrypt.DefaultCost)
	res, err := h.db.Exec(`
		INSERT INTO users (email, password_hash, role, is_verified, is_active, auth_provider)
		VALUES (?, ?, ?, ?, 1, 'admin_added')`, email, string(hash), role, isVerified)
	if err != nil {
		respondError(w, http.StatusInternalServerError, "Failed to create member user record")
		return
	}
	uid, _ := res.LastInsertId()
	pres, perr := h.db.Exec(`
		INSERT INTO alumni_profiles (user_id, first_name, last_name, batch_year, degree, department_id, campus_id, current_role, company, location, open_to_mentor)
		VALUES (?, ?, ?, ?, ?, ?, 1, ?, ?, ?, ?)`,
		uid, firstName, lastName, batch, degree, deptID, currentRole, company, location, req.OpenToMentor)
	if perr != nil {
		respondError(w, http.StatusInternalServerError, "Failed to create member profile")
		return
	}
	pid, _ := pres.LastInsertId()
	respondJSON(w, http.StatusCreated, map[string]interface{}{
		"success":    true,
		"id":         pid,
		"user_id":    uid,
		"message":    fmt.Sprintf("Added %s (%s) to verified directory!", strings.TrimSpace(firstName+" "+lastName), role),
	})
}

func (h *AlumniHandler) VerifyAlumni(w http.ResponseWriter, r *http.Request) {
	if !isAdminUser(h.db, r) {
		respondError(w, http.StatusForbidden, "Admin privileges required")
		return
	}
	id, err := strconv.Atoi(chi.URLParam(r, "id"))
	if err != nil || id <= 0 {
		respondError(w, http.StatusBadRequest, "Invalid alumni ID")
		return
	}
	var req struct {
		IsVerified bool `json:"is_verified"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		req.IsVerified = true
	}

	_, err = h.db.Exec(`
		UPDATE users u
		JOIN alumni_profiles p ON p.user_id = u.id
		SET u.is_verified = ?
		WHERE p.id = ? OR u.id = ?`, req.IsVerified, id, id)
	if err != nil {
		respondError(w, http.StatusInternalServerError, "Failed to update verification status")
		return
	}
	respondJSON(w, http.StatusOK, map[string]interface{}{
		"success":     true,
		"id":          id,
		"is_verified": req.IsVerified,
		"message":     "Verification status updated live!",
	})
}

func (h *AlumniHandler) BulkVerifyAlumni(w http.ResponseWriter, r *http.Request) {
	if !isAdminUser(h.db, r) {
		respondError(w, http.StatusForbidden, "Admin privileges required")
		return
	}
	res, err := h.db.Exec(`UPDATE users SET is_verified = 1 WHERE is_active = 1`)
	if err != nil {
		respondError(w, http.StatusInternalServerError, "Failed to bulk verify alumni")
		return
	}
	rows, _ := res.RowsAffected()
	respondJSON(w, http.StatusOK, map[string]interface{}{
		"success":  true,
		"affected": rows,
		"message":  "All active portal members verified!",
	})
}

func (h *AlumniHandler) ToggleMentor(w http.ResponseWriter, r *http.Request) {
	if !isAdminUser(h.db, r) {
		respondError(w, http.StatusForbidden, "Admin privileges required")
		return
	}
	id, err := strconv.Atoi(chi.URLParam(r, "id"))
	if err != nil || id <= 0 {
		respondError(w, http.StatusBadRequest, "Invalid alumni ID")
		return
	}
	var req struct {
		OpenToMentor bool `json:"open_to_mentor"`
	}
	_ = json.NewDecoder(r.Body).Decode(&req)

	_, err = h.db.Exec(`UPDATE alumni_profiles SET open_to_mentor = ? WHERE id = ? OR user_id = ?`, req.OpenToMentor, id, id)
	if err != nil {
		respondError(w, http.StatusInternalServerError, "Failed to update mentorship status")
		return
	}
	respondJSON(w, http.StatusOK, map[string]interface{}{
		"success":        true,
		"id":             id,
		"open_to_mentor": req.OpenToMentor,
		"message":        "Mentorship status updated!",
	})
}

func (h *AlumniHandler) DeleteAlumni(w http.ResponseWriter, r *http.Request) {
	if !isAdminUser(h.db, r) {
		respondError(w, http.StatusForbidden, "Admin privileges required")
		return
	}
	id, err := strconv.Atoi(chi.URLParam(r, "id"))
	if err != nil || id <= 0 {
		respondError(w, http.StatusBadRequest, "Invalid alumni ID")
		return
	}
	var uid sql.NullInt64
	_ = h.db.QueryRow("SELECT user_id FROM alumni_profiles WHERE id = ?", id).Scan(&uid)
	if uid.Valid && uid.Int64 > 0 {
		_, err = h.db.Exec("UPDATE users SET is_active = 0 WHERE id = ? AND role != 'admin'", uid.Int64)
	} else {
		_, err = h.db.Exec("DELETE FROM alumni_profiles WHERE id = ?", id)
	}
	if err != nil {
		respondError(w, http.StatusInternalServerError, "Failed to remove directory profile")
		return
	}
	respondJSON(w, http.StatusOK, map[string]interface{}{
		"success": true,
		"id":      id,
		"message": "Profile deactivated from directory.",
	})
}
