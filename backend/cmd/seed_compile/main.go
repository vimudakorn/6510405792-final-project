package main

import (
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"math/rand"
	"os"
	"path/filepath"
	"strings"
	"time"
)

type normalizedBundle struct {
	Meta struct {
		SeedVersion string `json:"seed_version"`
		DatasetName string `json:"dataset_name"`
		Timezone    string `json:"timezone"`
	} `json:"meta"`
	Generation struct {
		Seed            int64  `json:"seed"`
		TargetStores    int    `json:"target_stores"`
		TargetOrders    int    `json:"target_orders"`
		OwnerCount      int    `json:"owner_count"`
		CustomerCount   int    `json:"customer_count"`
		DaysBack        int    `json:"days_back"`
		DefaultPassword string `json:"default_password"`
		// ExplicitStores: one DB store per store_templates[] entry; store name/address from bundle without numeric suffixes.
		ExplicitStores bool `json:"explicit_stores,omitempty"`
	} `json:"generation"`
	StoreCategoryNames []string        `json:"store_category_names"`
	FoodCategoryNames  []string        `json:"food_category_names"`
	StoreTemplates     []storeTemplate `json:"store_templates"`
	// StoreTemplatePaths: optional JSON files (one storeTemplate each), merged after store_templates in list order.
	// Paths resolve relative to the bundle file's directory first, then the process working directory.
	StoreTemplatePaths []string       `json:"store_template_paths,omitempty"`
	MenuTemplates      []menuTemplate `json:"menu_templates"`
	AgeCohorts         []ageCohort    `json:"age_cohorts"`
}

type storeTemplate struct {
	StoreType string `json:"store_type"`
	// PrefixName: with default compile, becomes "PrefixName 01"; with explicit_stores, fallback display name if store_name is empty.
	PrefixName string `json:"prefix_name"`
	// StoreName: when explicit_stores, full store name (optional; default = prefix_name trimmed).
	StoreName string `json:"store_name,omitempty"`
	// AddressPrefix: default compile appends " N"; explicit_stores uses as full address if store_address is empty.
	AddressPrefix string `json:"address_prefix"`
	// StoreAddress: when explicit_stores, full address line (optional; default = address_prefix trimmed).
	StoreAddress       string   `json:"store_address,omitempty"`
	LatitudeCenter     float64  `json:"latitude_center"`
	LongitudeCenter    float64  `json:"longitude_center"`
	StoreCategoryNames []string `json:"store_category_names"`
	OpenHoursProfile   string   `json:"open_hours_profile"`
	// OpenHoursCustom: optional per-day hours; when non-empty, overrides open_hours_profile.
	// day_of_week uses 1..7 (1=Monday, 7=Sunday). Legacy 0 (Sunday) is accepted and normalized to 7.
	// Times are RFC3339 (date part ignored; use 1970-01-01 or any fixed day).
	OpenHoursCustom []dbOpenTime `json:"open_hours_custom,omitempty"`
	MenuTopics      []string     `json:"menu_topics"`
	// StoreImageLocal: relative path under seed_db --assets-root (e.g. stores/brand.jpg). Emitted to payload as store_image_local.
	StoreImageLocal string `json:"store_image_local,omitempty"`
	// Menus, when non-empty, defines this store type only (topic, name_pool, prices, attributes).
	// If empty, compiler uses global menu_templates filtered by menu_topics.
	Menus []menuTemplate `json:"menus,omitempty"`
	// CustomerCohortWeights: optional map age_cohort.code -> weight when picking customers for orders at stores built from this template.
	// Omitted cohorts get weight 0 (excluded). Empty map = any customer (legacy behavior).
	CustomerCohortWeights map[string]float64 `json:"customer_cohort_weights,omitempty"`
	// ReviewAvgStars: target mean star rating (1–5) for store reviews on those orders; 0 = use global weightedRating distribution.
	ReviewAvgStars float64 `json:"review_avg_stars,omitempty"`
	// ReviewProbability: fraction of orders that get a store review (0–1). Nil = default 0.65; explicit 0 = no reviews.
	ReviewProbability *float64 `json:"review_probability,omitempty"`
}

type menuTemplate struct {
	Topic              string   `json:"topic"`
	NamePool           []string `json:"name_pool"`
	PriceMin           float64  `json:"price_min"`
	PriceMax           float64  `json:"price_max"`
	FoodCategoryName   string   `json:"food_category_name"`
	WithSpiceAttribute bool     `json:"with_spice_attribute"`
	// Description: optional. Omitted/empty = compiled menu description is empty. With text: 0×"%s" = literal; 1×"%s" = menu name; 2×"%s" = name, store_code.
	Description string                  `json:"description,omitempty"`
	Attributes  []menuAttributeTemplate `json:"attributes"`
	// Items: same topic; each row can set its own price (or range). Optional per-row attributes[]
	// override template attributes for that menu only; omit attributes on a row to inherit template.
	// no_attributes: true on a row = no modifiers for that menu (does not inherit template).
	// When non-empty, name_pool / template price_min / price_max are ignored for name & base price.
	Items []menuItemTemplate `json:"items,omitempty"`
	// ImageLocal: default menu image file under assets root for rows that do not set items[].image_local.
	ImageLocal string `json:"image_local,omitempty"`
}

type menuItemTemplate struct {
	Name               string                  `json:"name"`
	Price              *float64                `json:"price,omitempty"` // fixed base when set (including 0)
	PriceMin           float64                 `json:"price_min,omitempty"`
	PriceMax           float64                 `json:"price_max,omitempty"`
	Description        string                  `json:"description,omitempty"` // overrides template; empty = empty description; else same %s rules as menuTemplate.description
	ImageLocal         string                  `json:"image_local,omitempty"` // per-item image under assets root (payload image_local)
	Attributes         []menuAttributeTemplate `json:"attributes,omitempty"`  // when non-empty, replaces template attributes for this row
	WithSpiceAttribute bool                    `json:"with_spice_attribute,omitempty"`
	// NoAttributes: true = this row has no modifiers (does not inherit template attributes).
	NoAttributes bool `json:"no_attributes,omitempty"`
}

type menuAttributeTemplate struct {
	Topic         string                       `json:"topic"`
	IsRequired    bool                         `json:"is_required"`
	IsMultiple    bool                         `json:"is_multiple"`
	SelectedCount int64                        `json:"selected_count"`
	Values        []menuAttributeValueTemplate `json:"values"`
}

type menuAttributeValueTemplate struct {
	Topic string  `json:"topic"`
	Price float64 `json:"price"`
}

type ageCohort struct {
	Code           string  `json:"code"`
	MinAge         int     `json:"min_age"`
	MaxAge         int     `json:"max_age"`
	Ratio          float64 `json:"ratio"`
	PeakOrderHours []int   `json:"peak_order_hours"`
}

type dbSeedPayload struct {
	Meta struct {
		SeedVersion string `json:"seed_version"`
		Mode        string `json:"mode"`
		DatasetName string `json:"dataset_name"`
		Timezone    string `json:"timezone"`
	} `json:"meta"`
	Users   []dbUser   `json:"users"`
	Stores  []dbStore  `json:"stores"`
	Menus   []dbMenu   `json:"menus"`
	Orders  []dbOrder  `json:"orders"`
	Reviews []dbReview `json:"reviews"`
}

type dbUser struct {
	Code        string `json:"code"`
	Role        string `json:"role"`
	Email       string `json:"email"`
	Password    string `json:"password"`
	FirstName   string `json:"first_name"`
	LastName    string `json:"last_name"`
	Gender      string `json:"gender"`
	DOB         string `json:"dob"`
	PhoneNumber string `json:"phone_number"`
}

type dbOpenTime struct {
	DayOfWeek int64  `json:"day_of_week"`
	OpenTime  string `json:"open_time"`
	CloseTime string `json:"close_time"`
}

type dbStore struct {
	Code               string       `json:"code"`
	OwnerCode          string       `json:"owner_code"`
	StoreName          string       `json:"store_name"`
	StoreType          string       `json:"store_type"`
	StoreStatus        string       `json:"store_status"`
	IsVerify           bool         `json:"is_verify"`
	StoreImagePath     string       `json:"store_image_path"`
	StoreImageLocal    string       `json:"store_image_local,omitempty"`
	Address            string       `json:"address"`
	Latitude           float64      `json:"latitude"`
	Longitude          float64      `json:"longitude"`
	PhoneNumber        string       `json:"phone_number"`
	StoreCategoryNames []string     `json:"store_category_names"`
	OpenTimes          []dbOpenTime `json:"open_times"`
}

type dbAttributeValue struct {
	Topic string  `json:"topic"`
	Price float64 `json:"price"`
}
type dbAttribute struct {
	Topic         string             `json:"topic"`
	IsRequired    bool               `json:"is_required"`
	IsMultiple    bool               `json:"is_multiple"`
	SelectedCount int64              `json:"selected_count"`
	Values        []dbAttributeValue `json:"values"`
}
type dbMenu struct {
	Code             string        `json:"code"`
	StoreCode        string        `json:"store_code"`
	FoodCategoryName string        `json:"food_category_name"`
	Topic            string        `json:"topic"`
	Name             string        `json:"name"`
	Description      string        `json:"description"`
	ImagePath        string        `json:"image_path"`
	ImageLocal       string        `json:"image_local,omitempty"`
	Price            float64       `json:"price"`
	Discount         float64       `json:"discount"`
	IsSale           bool          `json:"is_sale,omitempty"`
	Stock            int64         `json:"stock"`
	Attributes       []dbAttribute `json:"attributes"`
}

type dbOrderItem struct {
	MenuCode string `json:"menu_code"`
	Quantity int64  `json:"quantity"`
}
type dbOrder struct {
	Code                        string        `json:"code"`
	CustomerCode                string        `json:"customer_code"`
	StoreCode                   string        `json:"store_code"`
	OrderType                   string        `json:"order_type"`
	PaymentType                 string        `json:"payment_type"`
	Status                      string        `json:"status"`
	CreatedAt                   string        `json:"created_at"`
	CompletedAt                 string        `json:"completed_at"`
	TransportPrice              float64       `json:"transport_price"`
	SnapshotCustomerName        string        `json:"snapshot_customer_name"`
	SnapshotCustomerPhone       string        `json:"snapshot_customer_phone"`
	SnapshotCustomerAddress     string        `json:"snapshot_customer_address"`
	SnapshotCustomerAddressName string        `json:"snapshot_customer_address_name"`
	SnapshotCustomerLatitude    float64       `json:"snapshot_customer_latitude"`
	SnapshotCustomerLongitude   float64       `json:"snapshot_customer_longitude"`
	Items                       []dbOrderItem `json:"items"`
}

type dbReview struct {
	OrderCode string `json:"order_code"`
	Target    string `json:"target"`
	Rating    int64  `json:"rating"`
	Comment   string `json:"comment"`
	CreatedAt string `json:"created_at"`
}

func main() {
	inPath := flag.String("in", "seed/examples/realistic-25-stores.bundle.json", "normalized bundle input")
	outPath := flag.String("out", "seed/generated/db_seed_payload.json", "compiled output")
	mode := flag.String("mode", "db_direct", "compile mode: db_direct")
	flag.Parse()

	if *mode != "db_direct" {
		panic("only db_direct mode is supported by this compiler")
	}

	bundle, err := loadBundle(*inPath)
	if err != nil {
		panic(err)
	}
	payload, err := compileDBDirect(bundle)
	if err != nil {
		panic(err)
	}
	if err := writeJSON(*outPath, payload); err != nil {
		panic(err)
	}
	fmt.Printf("compiled %d stores, %d menus, %d orders -> %s\n", len(payload.Stores), len(payload.Menus), len(payload.Orders), *outPath)
}

func loadBundle(path string) (*normalizedBundle, error) {
	raw, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}
	var b normalizedBundle
	if err := json.Unmarshal(raw, &b); err != nil {
		return nil, err
	}
	extraStores, err := loadStoreTemplatesFromPaths(path, b.StoreTemplatePaths)
	if err != nil {
		return nil, err
	}
	b.StoreTemplates = append(b.StoreTemplates, extraStores...)
	if b.Generation.TargetStores <= 0 || b.Generation.TargetOrders <= 0 {
		return nil, errors.New("generation.target_stores and generation.target_orders must be > 0")
	}
	if len(b.StoreTemplates) == 0 || len(b.AgeCohorts) == 0 {
		return nil, errors.New("store_templates/age_cohorts are required")
	}
	for i, st := range b.StoreTemplates {
		if len(st.Menus) > 0 {
			if err := validateMenuTemplatesSlice(st.Menus, fmt.Sprintf("store_templates[%d].menus", i)); err != nil {
				return nil, err
			}
			continue
		}
		if len(b.MenuTemplates) == 0 {
			return nil, fmt.Errorf("store_templates[%d]: add menus[] or provide global menu_templates", i)
		}
	}
	if len(b.MenuTemplates) > 0 {
		if err := validateMenuTemplatesSlice(b.MenuTemplates, "menu_templates"); err != nil {
			return nil, err
		}
	}
	if b.Generation.Seed == 0 {
		b.Generation.Seed = 42
	}
	if b.Generation.DaysBack <= 0 {
		b.Generation.DaysBack = 45
	}
	if strings.TrimSpace(b.Generation.DefaultPassword) == "" {
		b.Generation.DefaultPassword = "Seed@1234"
	}
	if err := validateStoreTemplatesMenuTopics(&b); err != nil {
		return nil, err
	}
	for i := range b.StoreTemplates {
		if len(b.StoreTemplates[i].OpenHoursCustom) > 0 {
			normalizedRows, err := validateAndNormalizeOpenHoursCustom(
				b.StoreTemplates[i].OpenHoursCustom,
				fmt.Sprintf("store_templates[%d].open_hours_custom", i),
			)
			if err != nil {
				return nil, err
			}
			b.StoreTemplates[i].OpenHoursCustom = normalizedRows
		}
	}
	return &b, nil
}

func loadStoreTemplatesFromPaths(bundlePath string, paths []string) ([]storeTemplate, error) {
	if len(paths) == 0 {
		return nil, nil
	}
	out := make([]storeTemplate, 0, len(paths))
	for i, p := range paths {
		p = strings.TrimSpace(p)
		if p == "" {
			continue
		}
		fp, err := resolveBundleRefPath(bundlePath, p)
		if err != nil {
			return nil, fmt.Errorf("store_template_paths[%d]: %w", i, err)
		}
		raw, err := os.ReadFile(fp)
		if err != nil {
			return nil, fmt.Errorf("store_template_paths[%d] %q: %w", i, p, err)
		}
		var st storeTemplate
		if err := json.Unmarshal(raw, &st); err != nil {
			return nil, fmt.Errorf("store_template_paths[%d] %q: %w", i, p, err)
		}
		out = append(out, st)
	}
	return out, nil
}

// resolveBundleRefPath resolves p relative to the bundle file's directory, then falls back to the working directory.
func resolveBundleRefPath(bundlePath, p string) (string, error) {
	if filepath.IsAbs(p) {
		return p, nil
	}
	bdir := filepath.Dir(bundlePath)
	c1 := filepath.Clean(filepath.Join(bdir, p))
	if fi, err := os.Stat(c1); err == nil && !fi.IsDir() {
		return c1, nil
	}
	wd, err := os.Getwd()
	if err != nil {
		return "", err
	}
	return filepath.Clean(filepath.Join(wd, p)), nil
}

func normalizeDayOfWeek(day int64) (int64, error) {
	if day == 0 {
		return 7, nil // legacy Sunday format
	}
	if day < 1 || day > 7 {
		return 0, fmt.Errorf("day_of_week must be 1-7 (1=Monday, 7=Sunday)")
	}
	return day, nil
}

func validateAndNormalizeOpenHoursCustom(rows []dbOpenTime, ctx string) ([]dbOpenTime, error) {
	normalizedRows := make([]dbOpenTime, 0, len(rows))
	seen := make(map[int64]struct{}, len(rows))
	for i, r := range rows {
		normalizedDay, err := normalizeDayOfWeek(r.DayOfWeek)
		if err != nil {
			return nil, fmt.Errorf("%s[%d]: %w", ctx, i, err)
		}
		if _, dup := seen[normalizedDay]; dup {
			return nil, fmt.Errorf("%s: duplicate day_of_week %d", ctx, normalizedDay)
		}
		seen[normalizedDay] = struct{}{}
		if strings.TrimSpace(r.OpenTime) == "" || strings.TrimSpace(r.CloseTime) == "" {
			return nil, fmt.Errorf("%s[%d]: open_time and close_time are required", ctx, i)
		}
		if _, err := time.Parse(time.RFC3339, r.OpenTime); err != nil {
			return nil, fmt.Errorf("%s[%d].open_time: %w", ctx, i, err)
		}
		if _, err := time.Parse(time.RFC3339, r.CloseTime); err != nil {
			return nil, fmt.Errorf("%s[%d].close_time: %w", ctx, i, err)
		}
		r.DayOfWeek = normalizedDay
		normalizedRows = append(normalizedRows, r)
	}
	return normalizedRows, nil
}

func validateMenuTemplatesSlice(templates []menuTemplate, ctx string) error {
	if len(templates) == 0 {
		return fmt.Errorf("%s: must contain at least one menu template", ctx)
	}
	for i, mt := range templates {
		pfx := fmt.Sprintf("%s[%d]", ctx, i)
		if strings.TrimSpace(mt.Topic) == "" {
			return fmt.Errorf("%s: topic is required", pfx)
		}
		if len(mt.Items) > 0 {
			for ii, it := range mt.Items {
				if err := validateMenuItem(it, pfx, ii); err != nil {
					return err
				}
			}
		} else {
			if len(mt.NamePool) == 0 {
				return fmt.Errorf("%s: name_pool must not be empty (or use items[])", pfx)
			}
			if mt.PriceMin > mt.PriceMax {
				return fmt.Errorf("%s: price_min must be <= price_max", pfx)
			}
		}
		if strings.TrimSpace(mt.FoodCategoryName) == "" {
			return fmt.Errorf("%s: food_category_name is required", pfx)
		}
		if err := validateAttributeTemplates(mt.Attributes, pfx+".attributes"); err != nil {
			return err
		}
		if len(mt.Items) > 0 {
			for ii, it := range mt.Items {
				if it.NoAttributes {
					continue
				}
				ipfx := fmt.Sprintf("%s.items[%d].attributes", pfx, ii)
				if err := validateAttributeTemplates(it.Attributes, ipfx); err != nil {
					return err
				}
			}
		}
	}
	return nil
}

func validateAttributeTemplates(attrs []menuAttributeTemplate, pfx string) error {
	for ai, a := range attrs {
		if strings.TrimSpace(a.Topic) == "" {
			return fmt.Errorf("%s[%d]: topic is required", pfx, ai)
		}
		if len(a.Values) == 0 {
			return fmt.Errorf("%s[%d]: values must not be empty", pfx, ai)
		}
		for vi, v := range a.Values {
			if strings.TrimSpace(v.Topic) == "" {
				return fmt.Errorf("%s[%d].values[%d]: topic is required", pfx, ai, vi)
			}
		}
	}
	return nil
}

func validateMenuItem(it menuItemTemplate, pfx string, idx int) error {
	ipfx := fmt.Sprintf("%s.items[%d]", pfx, idx)
	if strings.TrimSpace(it.Name) == "" {
		return fmt.Errorf("%s: name is required", ipfx)
	}
	if it.NoAttributes && len(it.Attributes) > 0 {
		return fmt.Errorf("%s: no_attributes cannot be used with attributes", ipfx)
	}
	if it.NoAttributes && it.WithSpiceAttribute {
		return fmt.Errorf("%s: no_attributes cannot be used with with_spice_attribute", ipfx)
	}
	if it.Price != nil {
		return nil
	}
	if it.PriceMin > it.PriceMax {
		return fmt.Errorf("%s: price_min must be <= price_max", ipfx)
	}
	if it.PriceMin == 0 && it.PriceMax == 0 {
		return fmt.Errorf("%s: set price or non-zero price_min/price_max", ipfx)
	}
	return nil
}

func itemBasePrice(it menuItemTemplate, rng *rand.Rand) float64 {
	if it.Price != nil {
		return *it.Price
	}
	return it.PriceMin + rng.Float64()*(it.PriceMax-it.PriceMin)
}

func resolveMenuDescription(tpl menuTemplate, item *menuItemTemplate, name, storeCode string) string {
	if item != nil && strings.TrimSpace(item.Description) != "" {
		return formatMenuDescription(item.Description, name, storeCode)
	}
	if strings.TrimSpace(tpl.Description) != "" {
		return formatMenuDescription(tpl.Description, name, storeCode)
	}
	return ""
}

// formatMenuDescription: 0×"%s" = literal; 1×"%s" = menu name; 2+×"%s" = name, store_code (first two only).
func formatMenuDescription(template string, name, storeCode string) string {
	t := strings.TrimSpace(template)
	if t == "" {
		return ""
	}
	n := strings.Count(t, "%s")
	switch {
	case n >= 2:
		return fmt.Sprintf(t, name, storeCode)
	case n == 1:
		return fmt.Sprintf(t, name)
	default:
		return t
	}
}

func validateStoreTemplatesMenuTopics(b *normalizedBundle) error {
	if len(b.MenuTemplates) == 0 {
		return nil
	}
	known := map[string]struct{}{}
	for _, mt := range b.MenuTemplates {
		known[strings.TrimSpace(strings.ToLower(mt.Topic))] = struct{}{}
	}
	for idx, st := range b.StoreTemplates {
		if len(st.Menus) > 0 {
			continue
		}
		for _, top := range st.MenuTopics {
			k := strings.TrimSpace(strings.ToLower(top))
			if k == "" {
				continue
			}
			if _, ok := known[k]; !ok {
				return fmt.Errorf("store_templates[%d].menu_topics: unknown topic %q (no menu_templates[].topic matches)", idx, strings.TrimSpace(top))
			}
		}
	}
	return nil
}

// menuTemplatesForTopics returns menu templates whose topic is listed in topics.
// If topics is empty, all templates are used (backward compatible).
func menuTemplatesForTopics(all []menuTemplate, topics []string) []menuTemplate {
	if len(topics) == 0 {
		return all
	}
	allowed := make(map[string]struct{}, len(topics))
	for _, t := range topics {
		k := strings.TrimSpace(strings.ToLower(t))
		if k != "" {
			allowed[k] = struct{}{}
		}
	}
	if len(allowed) == 0 {
		return all
	}
	out := make([]menuTemplate, 0)
	for _, mt := range all {
		if _, ok := allowed[strings.TrimSpace(strings.ToLower(mt.Topic))]; ok {
			out = append(out, mt)
		}
	}
	return out
}

// applicableMenuTemplatesForStore returns per-store menus when set; otherwise global templates filtered by menu_topics.
func applicableMenuTemplatesForStore(st storeTemplate, global []menuTemplate) []menuTemplate {
	if len(st.Menus) > 0 {
		return st.Menus
	}
	return menuTemplatesForTopics(global, st.MenuTopics)
}

func compileDBDirect(b *normalizedBundle) (*dbSeedPayload, error) {
	rng := rand.New(rand.NewSource(b.Generation.Seed))
	payload := &dbSeedPayload{}
	payload.Meta.SeedVersion = b.Meta.SeedVersion
	payload.Meta.Mode = "db_direct"
	payload.Meta.DatasetName = b.Meta.DatasetName
	payload.Meta.Timezone = b.Meta.Timezone

	owners := generateOwners(b.Generation.OwnerCount, b.Generation.DefaultPassword)
	customers, cohortMap := generateCustomers(b.Generation.CustomerCount, b.AgeCohorts, b.Generation.DefaultPassword, rng)
	payload.Users = append(payload.Users, owners...)
	payload.Users = append(payload.Users, customers...)

	// Stores
	if b.Generation.ExplicitStores {
		n := len(b.StoreTemplates)
		if n == 0 {
			return nil, errors.New("explicit_stores: store_templates must not be empty")
		}
		if len(owners) < n {
			return nil, fmt.Errorf("explicit_stores: owner_count yields %d owners but need >= %d (one per store template)", len(owners), n)
		}
		for i := 0; i < n; i++ {
			payload.Stores = append(payload.Stores, buildStoreExplicit(i+1, owners[i].Code, b.StoreTemplates[i], rng))
		}
	} else {
		for i := 0; i < b.Generation.TargetStores; i++ {
			tpl := b.StoreTemplates[i%len(b.StoreTemplates)]
			owner := owners[i%len(owners)]
			payload.Stores = append(payload.Stores, buildStore(i+1, owner.Code, tpl, rng))
		}
	}

	// Menus: store_templates[].menus overrides global menu_templates; else menu_topics filters global list.
	menusByStore := map[string][]dbMenu{}
	for i, s := range payload.Stores {
		var storeTpl storeTemplate
		if b.Generation.ExplicitStores {
			storeTpl = b.StoreTemplates[i]
		} else {
			storeTpl = b.StoreTemplates[i%len(b.StoreTemplates)]
		}
		applicable := applicableMenuTemplatesForStore(storeTpl, b.MenuTemplates)
		if len(applicable) == 0 {
			applicable = b.MenuTemplates
		}
		if len(applicable) == 0 {
			return nil, fmt.Errorf("store %s: no menu templates (set store_templates[].menus or global menu_templates + menu_topics)", s.Code)
		}
		storeIdx := i + 1
		if b.Generation.ExplicitStores {
			// One menu row per items[] entry and per name_pool entry (catalog mode; prices/discounts from bundle, no duplicate topics loop).
			seq := 0
			for _, mt := range applicable {
				if len(mt.Items) > 0 {
					for ii := range mt.Items {
						seq++
						menu := buildMenuExplicitItem(storeIdx, seq, s.Code, mt, ii, rng)
						payload.Menus = append(payload.Menus, menu)
						menusByStore[s.Code] = append(menusByStore[s.Code], menu)
					}
					continue
				}
				for ni := range mt.NamePool {
					seq++
					menu := buildMenuExplicitNamePool(storeIdx, seq, s.Code, mt, ni, rng)
					payload.Menus = append(payload.Menus, menu)
					menusByStore[s.Code] = append(menusByStore[s.Code], menu)
				}
			}
			continue
		}
		perStoreMenus := 8 + (i % 5) // 8-12 menus/store (synthetic training mix)
		for j := 0; j < perStoreMenus; j++ {
			mt := applicable[(i+j)%len(applicable)]
			menu := buildMenu(storeIdx, j+1, s.Code, mt, rng)
			payload.Menus = append(payload.Menus, menu)
			menusByStore[s.Code] = append(menusByStore[s.Code], menu)
		}
	}

	// Orders + reviews
	now := time.Now()
	for i := 0; i < b.Generation.TargetOrders; i++ {
		storeIdx := rng.Intn(len(payload.Stores))
		store := payload.Stores[storeIdx]
		stTpl := storeTemplateForPayloadStore(b, storeIdx)
		custIdx := pickCustomerIndexForStoreTemplate(customers, cohortMap, stTpl.CustomerCohortWeights, rng)
		customer := customers[custIdx]
		cohort := cohortMap[customer.Code]
		storeMenus := menusByStore[store.Code]
		if len(storeMenus) == 0 {
			continue
		}
		createdAt := randomOrderTime(now, b.Generation.DaysBack, cohort.PeakOrderHours, rng)
		completedAt := createdAt.Add(time.Duration(20+rng.Intn(40)) * time.Minute)
		order := buildOrder(i+1, customer, store, storeMenus, createdAt, completedAt, rng)
		payload.Orders = append(payload.Orders, order)

		reviewProb := 0.65
		if stTpl.ReviewProbability != nil {
			p := *stTpl.ReviewProbability
			if p >= 0 && p <= 1 {
				reviewProb = p
			}
		}
		if rng.Float64() < reviewProb {
			payload.Reviews = append(payload.Reviews, dbReview{
				OrderCode: order.Code,
				Target:    "store",
				Rating:    reviewStarRating(stTpl.ReviewAvgStars, rng),
				Comment:   randomReviewText(rng),
				CreatedAt: completedAt.Add(time.Duration(10+rng.Intn(120)) * time.Minute).Format(time.RFC3339),
			})
		}
	}
	return payload, nil
}

func storeTemplateForPayloadStore(b *normalizedBundle, storeIdx int) storeTemplate {
	if b.Generation.ExplicitStores {
		return b.StoreTemplates[storeIdx]
	}
	return b.StoreTemplates[storeIdx%len(b.StoreTemplates)]
}

// pickCustomerIndexForStoreTemplate returns a customer index; if weights empty, uniform random.
func pickCustomerIndexForStoreTemplate(customers []dbUser, cohortMap map[string]ageCohort, weights map[string]float64, rng *rand.Rand) int {
	if len(customers) == 0 {
		return 0
	}
	if len(weights) == 0 {
		return rng.Intn(len(customers))
	}
	type weighted struct {
		idx int
		w   float64
	}
	var list []weighted
	for i, u := range customers {
		c := cohortMap[u.Code]
		w := weights[c.Code]
		if w <= 0 {
			continue
		}
		list = append(list, weighted{i, w})
	}
	if len(list) == 0 {
		return rng.Intn(len(customers))
	}
	var sum float64
	for _, x := range list {
		sum += x.w
	}
	r := rng.Float64() * sum
	var acc float64
	for _, x := range list {
		acc += x.w
		if r < acc {
			return x.idx
		}
	}
	return list[len(list)-1].idx
}

// reviewStarRating returns 1–5; targetMean <= 0 falls back to weightedRating.
func reviewStarRating(targetMean float64, rng *rand.Rand) int64 {
	if targetMean <= 0 {
		return weightedRating(rng)
	}
	if targetMean > 5 {
		targetMean = 5
	}
	if targetMean < 1 {
		targetMean = 1
	}
	x := targetMean + rng.NormFloat64()*0.65
	if x < 1 {
		x = 1
	}
	if x > 5 {
		x = 5
	}
	return int64(x + 0.5)
}

func generateOwners(n int, password string) []dbUser {
	if n <= 0 {
		n = 25
	}
	out := make([]dbUser, 0, n)
	for i := 1; i <= n; i++ {
		gender := "male"
		if i%2 == 0 {
			gender = "female"
		}
		out = append(out, dbUser{
			Code:        fmt.Sprintf("owner_%03d", i),
			Role:        "store_owner",
			Email:       fmt.Sprintf("seed.owner%03d@example.com", i),
			Password:    password,
			FirstName:   fmt.Sprintf("Owner%d", i),
			LastName:    "Seed",
			Gender:      gender,
			DOB:         fmt.Sprintf("%04d-06-15", 1982+(i%14)),
			PhoneNumber: fmt.Sprintf("081%07d", i),
		})
	}
	return out
}

func generateCustomers(n int, cohorts []ageCohort, password string, rng *rand.Rand) ([]dbUser, map[string]ageCohort) {
	if n <= 0 {
		n = 150
	}
	out := make([]dbUser, 0, n)
	cohortMap := make(map[string]ageCohort, n)
	cohortsExpanded := expandCohorts(cohorts, n)
	for i := 1; i <= n; i++ {
		c := cohortsExpanded[i-1]
		age := c.MinAge + rng.Intn(max(1, c.MaxAge-c.MinAge+1))
		year := time.Now().Year() - age
		gender := "male"
		if i%2 == 0 {
			gender = "female"
		}
		code := fmt.Sprintf("customer_%03d", i)
		u := dbUser{
			Code:        code,
			Role:        "customer",
			Email:       fmt.Sprintf("seed.customer%03d@example.com", i),
			Password:    password,
			FirstName:   fmt.Sprintf("Customer%d", i),
			LastName:    "Seed",
			Gender:      gender,
			DOB:         fmt.Sprintf("%04d-%02d-%02d", year, 1+rng.Intn(12), 1+rng.Intn(28)),
			PhoneNumber: fmt.Sprintf("082%07d", i),
		}
		out = append(out, u)
		cohortMap[code] = c
	}
	return out, cohortMap
}

func expandCohorts(cohorts []ageCohort, n int) []ageCohort {
	out := make([]ageCohort, 0, n)
	for _, c := range cohorts {
		count := int(float64(n) * c.Ratio)
		for i := 0; i < count; i++ {
			out = append(out, c)
		}
	}
	for len(out) < n {
		out = append(out, cohorts[len(out)%len(cohorts)])
	}
	return out[:n]
}

func buildStore(idx int, ownerCode string, tpl storeTemplate, rng *rand.Rand) dbStore {
	s := dbStore{
		Code:               fmt.Sprintf("store_%03d", idx),
		OwnerCode:          ownerCode,
		StoreName:          fmt.Sprintf("%s %02d", tpl.PrefixName, idx),
		StoreType:          tpl.StoreType,
		StoreStatus:        "open",
		IsVerify:           true,
		StoreImagePath:     fmt.Sprintf("seed/assets/store/store_%03d.jpg", idx),
		Address:            fmt.Sprintf("%s %d", tpl.AddressPrefix, idx),
		Latitude:           tpl.LatitudeCenter + (rng.Float64()-0.5)*0.04,
		Longitude:          tpl.LongitudeCenter + (rng.Float64()-0.5)*0.04,
		PhoneNumber:        fmt.Sprintf("02%07d", 1000000+idx),
		StoreCategoryNames: append([]string{}, tpl.StoreCategoryNames...),
		OpenTimes:          openTimesForTemplate(tpl),
	}
	if x := strings.TrimSpace(tpl.StoreImageLocal); x != "" {
		s.StoreImageLocal = x
	}
	return s
}

func openTimesForTemplate(tpl storeTemplate) []dbOpenTime {
	if len(tpl.OpenHoursCustom) > 0 {
		out := make([]dbOpenTime, len(tpl.OpenHoursCustom))
		copy(out, tpl.OpenHoursCustom)
		return out
	}
	return buildOpenTimes(tpl.OpenHoursProfile)
}

func buildStoreExplicit(idx int, ownerCode string, tpl storeTemplate, rng *rand.Rand) dbStore {
	name := strings.TrimSpace(tpl.StoreName)
	if name == "" {
		name = strings.TrimSpace(tpl.PrefixName)
	}
	if name == "" {
		name = fmt.Sprintf("Store %d", idx)
	}
	addr := strings.TrimSpace(tpl.StoreAddress)
	if addr == "" {
		addr = strings.TrimSpace(tpl.AddressPrefix)
	}
	s := dbStore{
		Code:               fmt.Sprintf("store_%03d", idx),
		OwnerCode:          ownerCode,
		StoreName:          name,
		StoreType:          tpl.StoreType,
		StoreStatus:        "open",
		IsVerify:           true,
		StoreImagePath:     fmt.Sprintf("seed/assets/store/store_%03d.jpg", idx),
		Address:            addr,
		Latitude:           tpl.LatitudeCenter + (rng.Float64()-0.5)*0.04,
		Longitude:          tpl.LongitudeCenter + (rng.Float64()-0.5)*0.04,
		PhoneNumber:        fmt.Sprintf("02%07d", 1000000+idx),
		StoreCategoryNames: append([]string{}, tpl.StoreCategoryNames...),
		OpenTimes:          openTimesForTemplate(tpl),
	}
	if x := strings.TrimSpace(tpl.StoreImageLocal); x != "" {
		s.StoreImageLocal = x
	}
	return s
}

func buildOpenTimes(profile string) []dbOpenTime {
	switch profile {
	case "breakfast_peak":
		return []dbOpenTime{{1, "1970-01-01T06:00:00Z", "1970-01-01T14:00:00Z"}, {2, "1970-01-01T06:00:00Z", "1970-01-01T14:00:00Z"}, {3, "1970-01-01T06:00:00Z", "1970-01-01T14:00:00Z"}, {4, "1970-01-01T06:00:00Z", "1970-01-01T14:00:00Z"}, {5, "1970-01-01T06:00:00Z", "1970-01-01T14:00:00Z"}}
	default: // lunch_dinner_peak
		return []dbOpenTime{{1, "1970-01-01T09:00:00Z", "1970-01-01T21:00:00Z"}, {2, "1970-01-01T09:00:00Z", "1970-01-01T21:00:00Z"}, {3, "1970-01-01T09:00:00Z", "1970-01-01T21:00:00Z"}, {4, "1970-01-01T09:00:00Z", "1970-01-01T21:00:00Z"}, {5, "1970-01-01T09:00:00Z", "1970-01-01T21:00:00Z"}, {6, "1970-01-01T10:00:00Z", "1970-01-01T22:00:00Z"}, {7, "1970-01-01T10:00:00Z", "1970-01-01T22:00:00Z"}}
	}
}

// buildMenuExplicitItem emits one DB menu for tpl.Items[itemIdx] (used when generation.explicit_stores is true).
func buildMenuExplicitItem(storeIdx, menuIdx int, storeCode string, tpl menuTemplate, itemIdx int, rng *rand.Rand) dbMenu {
	it := &tpl.Items[itemIdx]
	name := strings.TrimSpace(it.Name)
	price := explicitMenuItemPrice(*it)
	attrs := resolveMenuItemAttributes(tpl, it, rng)
	desc := resolveMenuDescription(tpl, it, name, storeCode)
	imgLocal := strings.TrimSpace(it.ImageLocal)
	if imgLocal == "" {
		imgLocal = strings.TrimSpace(tpl.ImageLocal)
	}
	out := dbMenu{
		Code:             fmt.Sprintf("menu_%03d_%02d", storeIdx, menuIdx),
		StoreCode:        storeCode,
		FoodCategoryName: tpl.FoodCategoryName,
		Topic:            tpl.Topic,
		Name:             name,
		Description:      desc,
		ImagePath:        fmt.Sprintf("seed/assets/menu/%s_%02d.jpg", storeCode, menuIdx),
		Price:            round2(price),
		Discount:         0,
		IsSale:           true,
		Stock:            int64(100 + itemIdx),
		Attributes:       attrs,
	}
	if imgLocal != "" {
		out.ImageLocal = imgLocal
	}
	return out
}

// buildMenuExplicitNamePool emits one menu per name_pool row when explicit_stores and no items[].
func buildMenuExplicitNamePool(storeIdx, menuIdx int, storeCode string, tpl menuTemplate, poolIdx int, rng *rand.Rand) dbMenu {
	name := strings.TrimSpace(tpl.NamePool[poolIdx])
	price := round2((tpl.PriceMin + tpl.PriceMax) / 2)
	if tpl.PriceMin == tpl.PriceMax {
		price = round2(tpl.PriceMin)
	}
	attrs := buildMenuAttributes(tpl, rng)
	desc := resolveMenuDescription(tpl, nil, name, storeCode)
	imgLocal := strings.TrimSpace(tpl.ImageLocal)
	out := dbMenu{
		Code:             fmt.Sprintf("menu_%03d_%02d", storeIdx, menuIdx),
		StoreCode:        storeCode,
		FoodCategoryName: tpl.FoodCategoryName,
		Topic:            tpl.Topic,
		Name:             name,
		Description:      desc,
		ImagePath:        fmt.Sprintf("seed/assets/menu/%s_%02d.jpg", storeCode, menuIdx),
		Price:            price,
		Discount:         0,
		IsSale:           true,
		Stock:            int64(80 + poolIdx),
		Attributes:       attrs,
	}
	if imgLocal != "" {
		out.ImageLocal = imgLocal
	}
	return out
}

func explicitMenuItemPrice(it menuItemTemplate) float64 {
	if it.Price != nil {
		return *it.Price
	}
	if it.PriceMax > it.PriceMin {
		return round2((it.PriceMin + it.PriceMax) / 2)
	}
	if it.PriceMin > 0 {
		return round2(it.PriceMin)
	}
	return 0
}

func buildMenu(storeIdx, menuIdx int, storeCode string, tpl menuTemplate, rng *rand.Rand) dbMenu {
	var name string
	var price float64
	var attrs []dbAttribute
	var item *menuItemTemplate
	if len(tpl.Items) > 0 {
		pick := rng.Intn(len(tpl.Items))
		it := &tpl.Items[pick]
		item = it
		name = strings.TrimSpace(it.Name)
		price = itemBasePrice(*it, rng)
		attrs = resolveMenuItemAttributes(tpl, it, rng)
	} else {
		name = tpl.NamePool[rng.Intn(len(tpl.NamePool))]
		price = tpl.PriceMin + rng.Float64()*(tpl.PriceMax-tpl.PriceMin)
		attrs = buildMenuAttributes(tpl, rng)
	}
	discount := 0.0
	if rng.Float64() < 0.15 {
		discount = float64(5 + rng.Intn(16))
		if discount > price*0.4 {
			discount = price * 0.25
		}
	}
	desc := resolveMenuDescription(tpl, item, name, storeCode)
	imgLocal := ""
	if item != nil && strings.TrimSpace(item.ImageLocal) != "" {
		imgLocal = strings.TrimSpace(item.ImageLocal)
	} else if strings.TrimSpace(tpl.ImageLocal) != "" {
		imgLocal = strings.TrimSpace(tpl.ImageLocal)
	}
	out := dbMenu{
		Code:             fmt.Sprintf("menu_%03d_%02d", storeIdx, menuIdx),
		StoreCode:        storeCode,
		FoodCategoryName: tpl.FoodCategoryName,
		Topic:            tpl.Topic,
		Name:             fmt.Sprintf("%s %d", name, menuIdx),
		Description:      desc,
		ImagePath:        fmt.Sprintf("seed/assets/menu/%s_%02d.jpg", storeCode, menuIdx),
		Price:            round2(price),
		Discount:         round2(discount),
		IsSale:           true,
		Stock:            int64(50 + rng.Intn(200)),
		Attributes:       attrs,
	}
	if imgLocal != "" {
		out.ImageLocal = imgLocal
	}
	return out
}

// resolveMenuItemAttributes: no_attributes skips all; else per-item attributes override template when non-empty.
func resolveMenuItemAttributes(tpl menuTemplate, item *menuItemTemplate, rng *rand.Rand) []dbAttribute {
	if item.NoAttributes {
		return []dbAttribute{}
	}
	if len(item.Attributes) > 0 {
		return buildAttributesFromTemplates(item.Attributes, item.WithSpiceAttribute, rng)
	}
	return buildMenuAttributes(tpl, rng)
}

func buildAttributesFromTemplates(src []menuAttributeTemplate, withSpice bool, rng *rand.Rand) []dbAttribute {
	attrs := make([]dbAttribute, 0, len(src))
	for _, a := range src {
		if strings.TrimSpace(a.Topic) == "" || len(a.Values) == 0 {
			continue
		}
		values := make([]dbAttributeValue, 0, len(a.Values))
		for _, v := range a.Values {
			if strings.TrimSpace(v.Topic) == "" {
				continue
			}
			values = append(values, dbAttributeValue{
				Topic: v.Topic,
				Price: round2(v.Price),
			})
		}
		if len(values) == 0 {
			continue
		}
		selectedCount := a.SelectedCount
		if selectedCount <= 0 {
			if a.IsMultiple {
				selectedCount = int64(min(2, len(values)))
			} else {
				selectedCount = 1
			}
		}
		attrs = append(attrs, dbAttribute{
			Topic:         a.Topic,
			IsRequired:    a.IsRequired,
			IsMultiple:    a.IsMultiple,
			SelectedCount: selectedCount,
			Values:        values,
		})
	}
	if withSpice && !hasAttributeTopic(attrs, "Spice Level") {
		attrs = append(attrs, defaultSpiceAttribute())
	}
	return attrs
}

func buildMenuAttributes(tpl menuTemplate, rng *rand.Rand) []dbAttribute {
	if len(tpl.Attributes) > 0 {
		return buildAttributesFromTemplates(tpl.Attributes, tpl.WithSpiceAttribute, rng)
	}

	// Backward compatible fallback for existing bundles.
	attrs := []dbAttribute{}
	if tpl.WithSpiceAttribute {
		attrs = append(attrs, defaultSpiceAttribute())
	}
	if rng.Float64() < 0.3 {
		attrs = append(attrs, dbAttribute{
			Topic:         "Add-ons",
			IsRequired:    false,
			IsMultiple:    true,
			SelectedCount: 2,
			Values: []dbAttributeValue{
				{Topic: "Fried Egg", Price: 12},
				{Topic: "Extra Protein", Price: 20},
			},
		})
	}
	return attrs
}

func defaultSpiceAttribute() dbAttribute {
	return dbAttribute{
		Topic:         "Spice Level",
		IsRequired:    true,
		IsMultiple:    false,
		SelectedCount: 1,
		Values: []dbAttributeValue{
			{Topic: "No Chili", Price: 0},
			{Topic: "Mild", Price: 0},
			{Topic: "Medium", Price: 0},
			{Topic: "Hot", Price: 0},
		},
	}
}

func hasAttributeTopic(attrs []dbAttribute, topic string) bool {
	target := strings.TrimSpace(strings.ToLower(topic))
	for _, a := range attrs {
		if strings.TrimSpace(strings.ToLower(a.Topic)) == target {
			return true
		}
	}
	return false
}

func randomOrderTime(now time.Time, daysBack int, peakHours []int, rng *rand.Rand) time.Time {
	dayOffset := rng.Intn(max(1, daysBack))
	base := now.AddDate(0, 0, -dayOffset)
	h := peakHours[rng.Intn(len(peakHours))]
	m := rng.Intn(60)
	return time.Date(base.Year(), base.Month(), base.Day(), h, m, 0, 0, time.FixedZone("ICT", 7*3600))
}

func buildOrder(idx int, customer dbUser, store dbStore, menus []dbMenu, createdAt, completedAt time.Time, rng *rand.Rand) dbOrder {
	nItems := 1 + rng.Intn(3)
	if nItems > len(menus) {
		nItems = len(menus)
	}
	items := make([]dbOrderItem, 0, nItems)
	for i := 0; i < nItems; i++ {
		m := menus[rng.Intn(len(menus))]
		items = append(items, dbOrderItem{MenuCode: m.Code, Quantity: int64(1 + rng.Intn(2))})
	}
	return dbOrder{
		Code:                        fmt.Sprintf("order_%06d", idx),
		CustomerCode:                customer.Code,
		StoreCode:                   store.Code,
		OrderType:                   choose(rng, "delivery", "pickup"),
		PaymentType:                 choose(rng, "cash", "promptpay"),
		Status:                      "completed",
		CreatedAt:                   createdAt.Format(time.RFC3339),
		CompletedAt:                 completedAt.Format(time.RFC3339),
		TransportPrice:              round2(10 + rng.Float64()*35),
		SnapshotCustomerName:        strings.TrimSpace(customer.FirstName + " " + customer.LastName),
		SnapshotCustomerPhone:       customer.PhoneNumber,
		SnapshotCustomerAddress:     "KU Area",
		SnapshotCustomerAddressName: "Home",
		SnapshotCustomerLatitude:    13.8471 + (rng.Float64()-0.5)*0.02,
		SnapshotCustomerLongitude:   100.5719 + (rng.Float64()-0.5)*0.02,
		Items:                       items,
	}
}

func weightedRating(rng *rand.Rand) int64 {
	v := rng.Float64()
	switch {
	case v < 0.05:
		return 2
	case v < 0.25:
		return 3
	case v < 0.7:
		return 4
	default:
		return 5
	}
}

func randomReviewText(rng *rand.Rand) string {
	pool := []string{
		"รสชาติดี ส่งไว",
		"อร่อย ปริมาณเหมาะสม",
		"เมนูหลากหลาย",
		"แพ็คดี อาหารยังร้อน",
		"ราคาเหมาะกับคุณภาพ",
	}
	return pool[rng.Intn(len(pool))]
}

func choose(rng *rand.Rand, a, b string) string {
	if rng.Float64() < 0.75 {
		return a
	}
	return b
}

func round2(v float64) float64 {
	return float64(int(v*100+0.5)) / 100
}

func writeJSON(path string, v interface{}) error {
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		return err
	}
	raw, err := json.MarshalIndent(v, "", "  ")
	if err != nil {
		return err
	}
	return os.WriteFile(path, raw, 0o644)
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}
