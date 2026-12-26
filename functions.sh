#!/bin/bash

add_app_to_dock() {
	app_location="${1:?'app_location is a required parameter'}"

	dockutil --add "${app_location}"
}
