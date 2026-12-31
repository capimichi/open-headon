// Package helpers holds the room-code rules shared by the server layers.
package helpers

import (
	"crypto/rand"
	"fmt"
	"math/big"
)

// Alphabet is the room-code alphabet: A-Z without I and O, digits 2-9 (32
// symbols). No ambiguous characters, and the client filters its input on the
// same set.
const Alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"

// CodeLength is the number of characters of a room code.
const CodeLength = 5

// ValidCode reports whether s is a well-formed room code.
func ValidCode(s string) bool {
	if len(s) != CodeLength {
		return false
	}
	for i := 0; i < len(s); i++ {
		if !isAlphabetByte(s[i]) {
			return false
		}
	}
	return true
}

func isAlphabetByte(b byte) bool {
	for i := 0; i < len(Alphabet); i++ {
		if Alphabet[i] == b {
			return true
		}
	}
	return false
}

// GenerateCode returns a cryptographically random room code.
func GenerateCode() (string, error) {
	out := make([]byte, CodeLength)
	max := big.NewInt(int64(len(Alphabet)))
	for i := range out {
		n, err := rand.Int(rand.Reader, max)
		if err != nil {
			return "", fmt.Errorf("room code: %w", err)
		}
		out[i] = Alphabet[n.Int64()]
	}
	return string(out), nil
}
