// DatabaseSQL demonstrates database/sql usage patterns.
//
// For a real database, add a driver to go.mod, e.g.:
//
//	go get github.com/mattn/go-sqlite3
//	db, err := sql.Open("sqlite3", "file:example.db")
package main

import (
	"context"
	"database/sql"
	"fmt"
	"time"
)

func main() {
	fmt.Println("=== database/sql Patterns ===\n")

	demonstrateConnectionPattern()
	demonstrateQueryPattern()
	demonstratePreparedStatementPattern()
	demonstrateTransactionPattern()
}

func demonstrateConnectionPattern() {
	fmt.Println("--- Connection ---")
	fmt.Println(`
	db, err := sql.Open("postgres", connString)
	if err != nil { return err }
	defer db.Close()

	db.SetMaxOpenConns(25)
	db.SetMaxIdleConns(5)
	db.SetConnMaxLifetime(5 * time.Minute)

	if err := db.PingContext(ctx); err != nil { return err }
	`)
	fmt.Println()
}

func demonstrateQueryPattern() {
	fmt.Println("--- Query ---")
	fmt.Println(`
	rows, err := db.QueryContext(ctx, "SELECT id, name FROM users")
	if err != nil { return err }
	defer rows.Close()

	for rows.Next() {
		var id int
		var name string
		if err := rows.Scan(&id, &name); err != nil { return err }
		fmt.Println(id, name)
	}
	return rows.Err()
	`)
	fmt.Println()
}

func demonstratePreparedStatementPattern() {
	fmt.Println("--- Prepared Statement ---")
	fmt.Println(`
	stmt, err := db.PrepareContext(ctx, "SELECT name FROM users WHERE id = $1")
	if err != nil { return err }
	defer stmt.Close()

	var name string
	err = stmt.QueryRowContext(ctx, 1).Scan(&name)
	`)
	fmt.Println()
}

func demonstrateTransactionPattern() {
	fmt.Println("--- Transaction ---")
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	// Pattern demonstration with nil DB (shows API only)
	var db *sql.DB
	_ = db

	fmt.Println(`
	tx, err := db.BeginTx(ctx, &sql.TxOptions{Isolation: sql.LevelReadCommitted})
	if err != nil { return err }
	defer tx.Rollback()

	_, err = tx.ExecContext(ctx, "INSERT INTO users (name) VALUES ($1)", "Alice")
	if err != nil { return err }

	return tx.Commit()
	`)
	fmt.Println("Context timeout configured:", ctx.Err() == nil)
}
