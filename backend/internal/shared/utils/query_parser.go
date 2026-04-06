package utils

import (
	"fmt"
	"strings"
)

// QueryCondition represents a single query condition
type QueryCondition struct {
	Field    string
	Operator string
	Value    string
}

// QueryGroup represents a group of conditions with logical operator
type QueryGroup struct {
	Conditions []QueryCondition
	Operator   string // "AND" or "OR"
}

// QueryParser parses complex query strings into structured conditions
type QueryParser struct{}

// NewQueryParser creates a new query parser
func NewQueryParser() *QueryParser {
	return &QueryParser{}
}

// ParseQuery parses a query string into QueryGroups
// Example: "username=admin,first_name<>john" or "username=admin|first_name<>john"
func (qp *QueryParser) ParseQuery(query string) ([]QueryGroup, error) {
	if strings.TrimSpace(query) == "" {
		return nil, nil
	}

	// Check if query contains OR operator (|)
	if strings.Contains(query, "|") {
		// Split by OR operator first (|)
		orGroups := strings.Split(query, "|")
		var groups []QueryGroup

		for _, orGroup := range orGroups {
			orGroup = strings.TrimSpace(orGroup)
			if orGroup == "" {
				continue
			}

			// Split by AND operator (,)
			andConditions := strings.Split(orGroup, ",")
			var conditions []QueryCondition

			for _, condition := range andConditions {
				condition = strings.TrimSpace(condition)
				if condition == "" {
					continue
				}

				parsedCondition, err := qp.parseCondition(condition)
				if err != nil {
					return nil, fmt.Errorf("failed to parse condition '%s': %w", condition, err)
				}

				conditions = append(conditions, parsedCondition)
			}

			if len(conditions) > 0 {
				groups = append(groups, QueryGroup{
					Conditions: conditions,
					Operator:   "AND",
				})
			}
		}

		if len(groups) > 0 {
			return groups, nil
		}
	} else {
		// No OR operator, split by AND operator (,)
		andConditions := strings.Split(query, ",")
		var conditions []QueryCondition

		for _, condition := range andConditions {
			condition = strings.TrimSpace(condition)
			if condition == "" {
				continue
			}

			parsedCondition, err := qp.parseCondition(condition)
			if err != nil {
				return nil, fmt.Errorf("failed to parse condition '%s': %w", condition, err)
			}

			conditions = append(conditions, parsedCondition)
		}

		if len(conditions) > 0 {
			return []QueryGroup{{
				Conditions: conditions,
				Operator:   "AND",
			}}, nil
		}
	}

	return nil, nil
}

// parseCondition parses a single condition string
// Example: "username=admin", "first_name<>john", "age>18", "first_name~%john%"
func (qp *QueryParser) parseCondition(condition string) (QueryCondition, error) {
	// Define operators in order of precedence (longer operators first)
	operators := []string{"<>", ">=", "<=", "~*", "~", "=", ">", "<"}

	var field, operator, value string
	var found bool

	for _, op := range operators {
		if strings.Contains(condition, op) {
			parts := strings.SplitN(condition, op, 2)
			if len(parts) == 2 {
				field = strings.TrimSpace(parts[0])
				value = strings.TrimSpace(parts[1])
				operator = strings.TrimSpace(op)
				found = true
				break
			}
		}
	}

	if !found {
		return QueryCondition{}, fmt.Errorf("invalid condition format: %s", condition)
	}

	// Use field name directly as database column
	// No validation needed - use field name as-is

	// Clean value (remove quotes if present)
	value = strings.Trim(value, `"'`)

	return QueryCondition{
		Field:    field,
		Operator: operator,
		Value:    value,
	}, nil
}

// BuildGORMWhere builds GORM where clause from parsed conditions
func (qp *QueryParser) BuildGORMWhere(groups []QueryGroup) (string, []interface{}) {
	if len(groups) == 0 {
		return "", nil
	}

	var whereClauses []string
	var args []interface{}

	for _, group := range groups {
		var groupClauses []string
		for _, condition := range group.Conditions {
			clause, conditionArgs := qp.buildConditionClauseWithTable(condition, "")
			groupClauses = append(groupClauses, clause)
			args = append(args, conditionArgs...)
		}

		if len(groupClauses) > 0 {
			// Only add parentheses if there are multiple conditions in the group
			if len(groupClauses) > 1 {
				whereClauses = append(whereClauses, "("+strings.Join(groupClauses, " AND ")+")")
			} else {
				whereClauses = append(whereClauses, groupClauses[0])
			}
		}
	}

	if len(whereClauses) > 1 {
		return strings.Join(whereClauses, " OR "), args
	}

	return whereClauses[0], args
}

// BuildGORMWhereWithTablePrefix is like BuildGORMWhere but prefixes each column with tableName
// when the field has no "." (e.g. email -> users.email). Already-qualified names are left unchanged.
func (qp *QueryParser) BuildGORMWhereWithTablePrefix(groups []QueryGroup, tableName string) (string, []interface{}) {
	if len(groups) == 0 {
		return "", nil
	}

	var whereClauses []string
	var args []interface{}

	for _, group := range groups {
		var groupClauses []string
		for _, condition := range group.Conditions {
			clause, conditionArgs := qp.buildConditionClauseWithTable(condition, tableName)
			groupClauses = append(groupClauses, clause)
			args = append(args, conditionArgs...)
		}

		if len(groupClauses) > 0 {
			if len(groupClauses) > 1 {
				whereClauses = append(whereClauses, "("+strings.Join(groupClauses, " AND ")+")")
			} else {
				whereClauses = append(whereClauses, groupClauses[0])
			}
		}
	}

	if len(whereClauses) > 1 {
		return strings.Join(whereClauses, " OR "), args
	}

	return whereClauses[0], args
}

func qualifyColumn(field, tableName string) string {
	if tableName == "" || strings.Contains(field, ".") {
		return field
	}
	return tableName + "." + field
}

// buildConditionClause builds a single condition clause for GORM
func (qp *QueryParser) buildConditionClause(condition QueryCondition) (string, []interface{}) {
	return qp.buildConditionClauseWithTable(condition, "")
}

func (qp *QueryParser) buildConditionClauseWithTable(condition QueryCondition, tableName string) (string, []interface{}) {
	col := qualifyColumn(condition.Field, tableName)

	// Handle NULL values
	upperValue := strings.ToUpper(condition.Value)
	if upperValue == "NULL" {
		switch condition.Operator {
		case "=":
			return col + " IS NULL", []interface{}{}
		case "<>":
			return col + " IS NOT NULL", []interface{}{}
		default:
			return col + " IS NULL", []interface{}{}
		}
	}

	switch condition.Operator {
	case "=":
		return col + " = ?", []interface{}{condition.Value}
	case "<>":
		return col + " <> ?", []interface{}{condition.Value}
	case ">":
		return col + " > ?", []interface{}{condition.Value}
	case "<":
		return col + " < ?", []interface{}{condition.Value}
	case ">=":
		return col + " >= ?", []interface{}{condition.Value}
	case "<=":
		return col + " <= ?", []interface{}{condition.Value}
	case "~":
		// Auto-add % wildcards if not already present
		likeValue := condition.Value
		if !strings.HasPrefix(likeValue, "%") && !strings.HasSuffix(likeValue, "%") {
			// If no % at all, wrap with % on both sides for contains search
			likeValue = "%" + likeValue + "%"
		}
		return col + " LIKE ?", []interface{}{likeValue}
	case "~*":
		// Auto-add % wildcards if not already present (case-insensitive)
		likeValue := condition.Value
		if !strings.HasPrefix(likeValue, "%") && !strings.HasSuffix(likeValue, "%") {
			// If no % at all, wrap with % on both sides for contains search
			likeValue = "%" + likeValue + "%"
		}
		return col + " ILIKE ?", []interface{}{likeValue}
	default:
		return col + " = ?", []interface{}{condition.Value}
	}
}
