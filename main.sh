#!/usr/bin/env bash

# From sharkdp/bat
BLANK=$'\033[0m'
ORANGE=$'\033[38;2;246;170;17m'
PURPLE=$'\033[38;2;190;132;255m'
RED=$'\033[38;2;249;38;114m'
GREEN=$'\033[38;2;166;226;46m'

fatal() {
	echo "[fatal] $*" >&2
	exit 1
}

cleanup() {
    echo
    echo "Stopping all jobs..."
    kill 0 # kill entire process group
    exit 130 # 130 = terminated by Ctrl+C
}

usage() {
	cat <<- EOF
	${ORANGE}Usage: ${PURPLE}$0 ${BLANK}[OPTIONS] SOURCE TARGET
	${ORANGE}
	Arguments: ${RED}
	  SOURCE ${BLANK}
	    File or directory to convert
		${RED}
	  TARGET ${BLANK}
	    Output directory where converted files are placed
	${ORANGE}
	Options: ${GREEN}
	  -r ${BLANK}
	    Revert .xml file to .mca, in this case the SOURCE is the directory with
	    all of the .xml files and the TARGET is the world's region file, I heavily
	    recommend to backup the world before overwriting its region folder.
		${GREEN}
	  -j <jobs> ${BLANK}
	    How many parallel jobs to spawn (defaults to the number of processing
	    units available)
	EOF
}

setup-mcwutil() {
	[ -x mcwutil ] && return
	[ -d mcwutil-git ] && rm -rf mcwutil-git
	git clone --depth 1 https://gitlab.com/Hawk777/mcwutil.git mcwutil-git
	if [ $? != 0 ]; then
		echo "git clone failed! Check if git is installed!"
		exit 1
	fi
	pushd mcwutil-git 1>/dev/null || exit 1
	../patch.sh
	make || exit 1
	mv build/bin/mcwutil .. || exit 1
	popd 1>/dev/null || exit 1
	rm -rf mcwutil-git || exit 1
}

main() {

	local revert=
	local jobs=
	local OPTIND OPTARG opt

	while getopts 'j:rh' opt; do
		case "$opt" in
			h) usage; exit 0;;
			j) jobs=$OPTARG;;
			r) revert=1;;
			*) usage; exit 1;;
		esac
	done
	shift $((OPTIND - 1))

	if [ -z "$jobs" ]; then
		jobs="$(nproc)"
	fi

	if [[ $# != 2 ]]; then
		usage
		exit 1
	fi

	setup-mcwutil

	SOURCE="$1"
	TARGET="$2"

	mkdir -p "$TARGET" || exit 1

	if [ -d "$SOURCE" ]; then
		if [ -z "$revert" ]; then
			SOURCE=( "$SOURCE"/*.mca )
		else
			# shellcheck disable=SC2128
			SOURCE=( "$SOURCE"/*/ )
		fi
	else
		SOURCE=( "${SOURCE[@]}" )
	fi

	trap cleanup SIGINT

	if [ -z "$revert" ]; then
		for ((i=0; i<jobs; i++)); do
			(
				for ((j=i; j<${#SOURCE[@]}; j+=jobs)); do
					local file filename
					file=${SOURCE[j]}
					printf "[%02d] Processing file \"%s\"...\n" "$i" "$file"
					filename=${file##*/}
					filename=${filename%'.mca'}
					mkdir -p "$TARGET/$filename"
					./mcwutil region-unpack "$file" "$TARGET/$filename"
					local chunk chunksource chunktarget
					for chunk in "$TARGET/$filename"/*.zlib; do
						chunksource="$chunk"
						chunktarget=${chunk%'.zlib'}
						./mcwutil zlib-decompress "$chunksource" "$chunktarget"
						rm "$chunksource"
						chunksource="$chunktarget"
						chunktarget="${chunksource%'.nbt'}.xml"
						./mcwutil nbt-to-xml "$chunksource" "$chunktarget"
						rm "$chunksource"
					done
				done
				exit 0
			) &
		done
	else
		for ((i=0; i<jobs; i++)); do
			(
				for ((j=i; j<${#SOURCE[@]}; j+=jobs)); do
					local dir dirname
					dir=${SOURCE[j]}
					dir=${dir%/}
					dirname=${dir##*/}
					printf "[%02d] Processing directory \"%s\"...\n" "$i" "$dir"
					for region in "$dir"/*; do
						if [[ "$region" == *"metadata.xml" ]]; then
							continue
						fi
						regionsource="$region"
						regiontarget="${region%'.xml'}.nbt"
						./mcwutil nbt-from-xml "$regionsource" "$regiontarget"
						regionsource="$regiontarget"
						regiontarget="$regionsource.zlib"
						./mcwutil zlib-compress "$regionsource" "$regiontarget"
						rm "$regionsource"
					done
					./mcwutil region-pack "$dir" "$TARGET/$dirname.mca"
					rm "$dir"/*.nbt.zlib
					local chunk chunksource chunktarget
				done
				exit 0
			) &
		done
	fi
	wait
}

main "$@"
