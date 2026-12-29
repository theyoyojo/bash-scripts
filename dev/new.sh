#!/bin/bash
# new.sh v1 created 15 January 2019
# By Joel Savitz <jsavitz@redhat.com>
#
# Purpose: Creates a new shell script with a few lines of starter code and
#+executable permisisons set
# Note: requires installation


VERSION=1.1
SUCCESS=0
E_INCORRECT_USAGE=1
E_NO_OVERWRITE=2
E_CREATE_FAILED=3

usage() {
	echo "Usage: ${0##*/} <new_script_filename>"
	exit $E_INCORRECT_USAGE
}
# add option to open new file in vim?

hello_there() {
	printf "Hello there, user. I am  %s v%s\n" "${0##*/}" "$VERSION"
}

# Add option for custom date specifier?
generate_script() {

	# Create missing parents for names like test.d/test.sh.
	mkdir -p -- "${ABSOLUTE_PATH%/*}" || return 1

	# A note about the temporal aspect of creation
	local TODAY=$(date '+%d %B %Y')

	# Sign the header with identity fetched from git config
	# I assume the user has this configured if they cloned this repo
	local GIT_NAME="$(git config --get user.name)"
	local GIT_EMAIL="$(git config --get user.email)"

	# Don't overwrite a file created after check_if_exists.
	(
		set -o noclobber
		printf '#!/bin/bash\n# %s v1 created %s \n# By %s <%s>\n#\n# Purpose: \n\n\nexit' \
			"$1" "$TODAY" "$GIT_NAME" "$GIT_EMAIL" > "$ABSOLUTE_PATH"
	) || return 1
	chmod a+x -- "$ABSOLUTE_PATH" || return 1

	# Tell user about what has taken place
	printf "Created a blank bash script named \"%s\"\n" "$1"
}

# Does the first argument exist?
check_args() {
	if [[ -z $1 || $1 == /* || $1 == */ || /$1/ == */../* ]]
	then
		usage
	fi
	if [[ ! -d $SCRIPT_DIR ]]
	then
		printf 'SCRIPT_DIR must point to the installed scripts directory.\n' >&2
		exit $E_INCORRECT_USAGE
	fi
}

# If the file exists, don't overwrite
check_if_exists() {
	if [[ -e $ABSOLUTE_PATH || -L $ABSOLUTE_PATH ]]
	then
		printf 'File "%s" exists. Will not overwrite.\n' "$1"
		exit $E_NO_OVERWRITE
	fi
}

# Main entry point for script
hello_there

 # Determinethe absolute file path
ABSOLUTE_PATH="$SCRIPT_DIR/../dev/$1"

# Validate preconditions for main body execution

# User must supply one or more arguments
check_args "$1"

# The filename given as the first argument must not exist in $SCRIPT_DIR/../dev/
check_if_exists "$1"

# If the file does not exist, generate it
generate_script "$1" || exit $E_CREATE_FAILED

exit $SUCCESS
