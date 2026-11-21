package main

import (
	"context"
	"errors"
	"flag"
	"fmt"
	"io/fs"
	"math/rand/v2"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"syscall"
	"time"
)

var file_path string = `~/Pictures/assets/wallpapers`

func restart_hyprpaper(ctx context.Context) error {
	stop_ctx, cancel := context.WithTimeout(ctx, 3*time.Second)
	defer cancel()

	stopCmd := exec.CommandContext(stop_ctx, "pkill", "-x", "hyprpaper")
	if err := stopCmd.Run(); err != nil {
		var exitErr *exec.ExitError
		if !(errors.As(err, &exitErr) && exitErr.ExitCode() == 1) {
			return fmt.Errorf("stop hyprpaper: %w", err)
		}
	}

	select {
	case <-time.After(150 * time.Millisecond):
	case <-ctx.Done():
		return ctx.Err()
	}

	startCmd := exec.Command("hyprpaper")
	startCmd.SysProcAttr = &syscall.SysProcAttr{
		Setsid: true,
	}

	if err := startCmd.Start(); err != nil {
		return fmt.Errorf("start hyprpaper: %w", err)
	}

	if startCmd.Process != nil {
		_ = startCmd.Process.Release()
	}

	return nil
}

func home_path(path string) string {
	home, err := os.UserHomeDir()
	if err != nil {
		return path
	}
	if path[:2] == "~/" {
		return filepath.Join(home, path[2:])
	}
	return path
}

func random_wall() string {

	var chosen string
	var seen int

	file_path := home_path(file_path)
	err := filepath.Walk(file_path, func(path string, info fs.FileInfo, err error) error {
		if err != nil {
			fmt.Printf("prevent panic by handling failure accessing a path %q: %v\n", path, err)
			return err
		}
		if !info.IsDir() {
			ext := strings.ToLower(filepath.Ext(path))
			if ext == ".png" || ext == ".jpg" || ext == ".jpeg" {
				seen++
				if rand.IntN(seen) == 0 {
					chosen = path
				}
			}
		}

		return nil
	})

	if err != nil {
		return ""
	}
	return chosen
}

func main() {

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)

	wal := random_wall()

	wal_path := flag.String("wallpaper", "", "optional path to a wallpaper image")
	flag.Parse()

	if *wal_path != "" {
		wal = home_path(*wal_path)
	} 

	cmd := exec.Command(
		"matugen",
		"image",
		wal,
		"--mode", "smart",
		"--type", "scheme-vibrant",
		"--prefer", "saturation",
	)

	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr

	if err := cmd.Run(); err != nil {
		var exitErr *exec.ExitError
		if errors.As(err, &exitErr) {
			os.Exit(exitErr.ExitCode())
		}
		fmt.Fprintf(os.Stderr, "failed to run matugen: %v\n", err)
		os.Exit(1)
	}

	defer cancel()

	if err := restart_hyprpaper(ctx); err != nil {
		fmt.Println("error:", err)
		return
	}

	fmt.Println("hyprpaper restarted")
}
