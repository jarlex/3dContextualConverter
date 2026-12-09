package main

import "testing"

func TestOutputPath(t *testing.T) {
	tests := []struct {
		name  string
		input string
		want  string
		bad   bool
	}{
		{name: "OBJ beside source", input: `models\model.obj`, want: `models\model.stl`},
		{name: "case insensitive extension", input: "part.3MF", want: "part.stl"},
		{name: "3DS", input: "part.3ds", want: "part.stl"},
		{name: "unsupported", input: "part.ply", bad: true},
		{name: "extensionless", input: "part", bad: true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got, err := outputPath(tt.input)
			if (err != nil) != tt.bad {
				t.Fatalf("outputPath() error = %v, want error %v", err, tt.bad)
			}
			if !tt.bad && got != tt.want {
				t.Fatalf("outputPath() = %q, want %q", got, tt.want)
			}
		})
	}
}
