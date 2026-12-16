package api

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"os"
	"strings"
	"time"
)

type infinityBlipRPCRequest struct {
	JSONRPC string         `json:"jsonrpc"`
	ID      int            `json:"id"`
	Method  string         `json:"method"`
	Params  map[string]any `json:"params,omitempty"`
}

type infinityBlipRPCResponse struct {
	Result struct {
		Content []struct {
			Type string `json:"type"`
			Text string `json:"text"`
		} `json:"content"`
		IsError bool `json:"isError"`
	} `json:"result"`
	Error *struct {
		Message string `json:"message"`
	} `json:"error,omitempty"`
}

func infinityBlipURL() string {
	return strings.TrimSpace(os.Getenv("INFINITY_BLIP_MCP_URL"))
}

func callInfinityBlipTool(ctx context.Context, mcpURL, toolName string, args map[string]any) (string, error) {
	if args == nil {
		args = map[string]any{}
	}
	payload, err := json.Marshal(infinityBlipRPCRequest{
		JSONRPC: "2.0",
		ID:      1,
		Method:  "tools/call",
		Params: map[string]any{
			"name":      toolName,
			"arguments": args,
		},
	})
	if err != nil {
		return "", err
	}

	req, err := http.NewRequestWithContext(ctx, http.MethodPost, mcpURL, bytes.NewReader(payload))
	if err != nil {
		return "", err
	}
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("Accept", "application/json, text/event-stream")

	client := &http.Client{Timeout: 20 * time.Second}
	resp, err := client.Do(req)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()

	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return "", err
	}
	if resp.StatusCode >= 400 {
		return "", fmt.Errorf("infinity-blip HTTP %d: %s", resp.StatusCode, string(body))
	}

	// Support both direct JSON and SSE "data: {...}" payloads
	jsonBody := strings.TrimSpace(string(body))
	if strings.Contains(jsonBody, "data:") {
		for _, line := range strings.Split(jsonBody, "\n") {
			line = strings.TrimSpace(line)
			if strings.HasPrefix(line, "data:") {
				cand := strings.TrimSpace(strings.TrimPrefix(line, "data:"))
				if strings.HasPrefix(cand, "{") {
					jsonBody = cand
				}
			}
		}
	}

	var parsed infinityBlipRPCResponse
	if err := json.Unmarshal([]byte(jsonBody), &parsed); err != nil {
		return jsonBody, nil
	}
	if parsed.Error != nil {
		return "", fmt.Errorf("infinity-blip error: %s", parsed.Error.Message)
	}
	var out strings.Builder
	for _, c := range parsed.Result.Content {
		if c.Text != "" {
			if out.Len() > 0 {
				out.WriteString("\n")
			}
			out.WriteString(c.Text)
		}
	}
	if parsed.Result.IsError {
		return "", fmt.Errorf("infinity-blip tool error: %s", out.String())
	}
	return out.String(), nil
}

func (s *Server) handleInfinityBlipStatus(w http.ResponseWriter, r *http.Request) {
	url := infinityBlipURL()
	email := strings.TrimSpace(os.Getenv("INFINITY_BLIP_ACCOUNT_EMAIL"))
	resp := map[string]any{
		"configured":   url != "",
		"membersHub":   "https://mcp.infinityblip.com/members",
		"accountEmail": email,
		"tools": []string{
			"get_usage_info (0 Qx)",
			"list_prompt_atoms (0 Qx)",
			"generate_optimal_prompt (1-2 Qx)",
			"generate_ensemble_prompt (2+ Qx)",
			"generate_mesh_prompt (15+ Qx)",
		},
	}
	if url != "" {
		usage, err := callInfinityBlipTool(r.Context(), url, "get_usage_info", map[string]any{})
		if err != nil {
			resp["connectorStatus"] = "error"
			resp["connectorError"] = err.Error()
		} else {
			resp["connectorStatus"] = "live"
			resp["usageSummary"] = usage
		}
	} else {
		resp["connectorStatus"] = "not_configured"
		resp["setupHint"] = "Set INFINITY_BLIP_MCP_URL=https://mcp.infinityblip.com/l/{slug}/mcp in environment variables or .mcp.json"
	}
	writeJSON(w, http.StatusOK, resp)
}

func (s *Server) handleInfinityBlipBrief(w http.ResponseWriter, r *http.Request) {
	var body struct {
		Goal      string `json:"goal"`
		Role      string `json:"role"`      // brand_art_director | visual_director | seo_strategist | customer_concierge
		Crazy     string `json:"crazy"`     // A-Z
		ConfirmQx int    `json:"confirmQx"` // >0 to execute live MCP call when configured
	}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		writeError(w, http.StatusBadRequest, "invalid brief request")
		return
	}
	if strings.TrimSpace(body.Goal) == "" {
		writeError(w, http.StatusBadRequest, "goal is required")
		return
	}
	if body.Crazy == "" {
		body.Crazy = "A"
	}

	roleAtoms := map[string]string{
		"brand_art_director": "Brand art director: lock palette (#123985 Royal Cobalt, #FCFBFA Canvas, folk mandala accents), serif typography, and negative space.",
		"visual_director":    "Visual director: specify lighting, camera framing, mirror reflections, and surface texture before adjectives.",
		"seo_strategist":     "SEO & AEO strategist: lead with answer-first takeaways, structured FAQPage Schema.org Q&A, and authentic Kutch Lippan craft terms.",
		"customer_concierge": "Customer-ear listener: translate buyer occasion (housewarming, Diwali, sangeet bulk) into concrete sizing, lead time, and dispatch steps.",
	}
	atomHint := roleAtoms[body.Role]
	if atomHint == "" {
		atomHint = roleAtoms["brand_art_director"]
	}

	url := infinityBlipURL()
	if url != "" && body.ConfirmQx > 0 {
		brief, err := callInfinityBlipTool(r.Context(), url, "generate_optimal_prompt", map[string]any{
			"goal":          body.Goal,
			"crazy":         strings.ToUpper(body.Crazy),
			"confirm_qx":    body.ConfirmQx,
			"extra_context": "Brand: Transcendental Paintings (Lippan Art, Mirror Mosaic, Dot Art by Drashti). " + atomHint,
		})
		if err != nil {
			writeError(w, http.StatusBadGateway, err.Error())
			return
		}
		writeJSON(w, http.StatusOK, map[string]any{
			"source":    "infinity_blip_live",
			"qxSpent":   body.ConfirmQx,
			"briefText": brief,
		})
		return
	}

	localBrief := fmt.Sprintf(`1. ROLE
%s

2. TASK
%s

3. BRAND CONTEXT (Transcendental Paintings · Made by Drashti)
- Mediums: Lippan Art, Mirror Mosaic, Dot Art
- Visual System: Crisp Ivory Canvas (#FCFBFA), Royal Cobalt (#123985), Folk Mandala accents (#E24A8D, #A4CE4E, #12A8C9)
- Contact: WhatsApp +91 9930643066 · @transcendental_paintings

4. STRUCTURE & QUALITY CONSTRAINTS
- Present recommendations in priority order with concrete sizes, INR pricing, and verifiable acceptance criteria.
- %s`, atomHint, body.Goal, func() string {
		if url == "" {
			return "Preview mode (0 Qx spent). Add INFINITY_BLIP_MCP_URL to run live Infinity Blip Mesh/Edge optimization."
		}
		return "Preview mode (confirmQx=0, 0 Qx spent). Pass confirmQx=1 (or 2 for crazy B-Z) to debit prepaid Qx."
	}())

	writeJSON(w, http.StatusOK, map[string]any{
		"source":     "studio_preview",
		"qxSpent":    0,
		"configured": url != "",
		"briefText":  localBrief,
	})
}
