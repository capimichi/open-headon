package helpers

import "testing"

func TestValidCode(t *testing.T) {
	good := []string{"ABCDE", "23456", "ZZZZZ", "A2B3C", "HHHHH", "YYYYY"}
	for _, c := range good {
		if !ValidCode(c) {
			t.Errorf("ValidCode(%q) = false, want true", c)
		}
	}
	bad := []string{"", "ABCD", "ABCDEF", "ABCD1", "ABCD0", "ABCDI", "ABCDO", "abcde", "ABCD-", "ABCD "}
	for _, c := range bad {
		if ValidCode(c) {
			t.Errorf("ValidCode(%q) = true, want false", c)
		}
	}
}

func TestGenerateCode(t *testing.T) {
	seen := map[string]bool{}
	for i := 0; i < 500; i++ {
		c, err := GenerateCode()
		if err != nil {
			t.Fatalf("GenerateCode: %v", err)
		}
		if !ValidCode(c) {
			t.Fatalf("GenerateCode returned invalid code %q", c)
		}
		seen[c] = true
	}
	if len(seen) < 400 {
		t.Fatalf("GenerateCode collides too often: %d distinct in 500", len(seen))
	}
}
