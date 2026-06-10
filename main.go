package main

import (
	log "github.com/sirupsen/logrus"

	"github.com/a06342637/xrayr/cmd"
)

func main() {
	if err := cmd.Execute(); err != nil {
		log.Fatal(err)
	}
}
