#!/usr/bin/env sh

if [ "$(id -u)" != 0 ]; then
	case "$1" in
	add|del|update|new|new-portable) exec doas upm "$@" ;;
	esac
fi

set -e
script_dir="$(dirname "$(readlink -f "$0")")"

# atomic updates
# create a BTRFS subvolume for new /usr
# create a new sdboot entry file with new kernel and initramfs and usrflags=

# ensure single instance for mutating operations
ensure_single_instance() {
	[ -e /tmp/upm-lock ] && {
		# ask user if she wants to remove the lock, and exit if not
		exit
	}
	trap "trap - EXIT; rm /tmp/upm-lock" EXIT INT TERM QUIT HUP PIPE
	touch /tmp/upm-lock
}

upm_download() {
	if [ "$(id -u)" = 0 ]; then
		state_dir=/var/lib
		cache_dir=/var/cache
	else
		state_dir="$XDG_STATE_HOME"
		[ -z "$state_dir" ] && state_dir="$HOME"/.local/state
		cache_dir="$XDG_CACHE_HOME"
		[ -z "$cache_dir" ] && cache_dir="$HOME"/.cache
	fi
	mkdir -p "$state_dir" "$cache_dir"
	
	# download source packages into "$cache_dir"/upm/packages/src/<gnunet-namesapce>/<pkg-name>/
	# download built packages into  "$cache_dir"/upm/packages/<arch>/<gnunet-namesapce>/<pkg-name>/
	
	# if gn_namespace is revoked try the alternative ones from .data/gnunet/$gn_namespace
	# also print a warning
}

upm_build() {
	if [ -z "$3" ]; then
		project_dir="$2"
		[ -z "$project_dir" ] && project_dir=.
			
		if [ -f "$2/0.upm" ]; then
			upmb "$project_dir"
		else
			# search for ".upm" in "$project_dir"
			# the first one found, plus those sibling directories containing a .upm, are the packages to be built
			# run upmb for each
		fi
	else
		upmb "$2" "$3"
	fi
	
	# search for ".upm" in "$project_dir"
	# the first one found, plus those sibling directories containing a .upm, are the packages to be built
	
	# when installing a compiled package increment the count of its deps
	# when installing from source, do that to its build deps too
	# if the .upm script uses git 
	# upm add $gnns git openssh
	
	# run .upm inside bubblewrap sandbox, which have write access only to it's own build dir
	# https://wiki.archlinux.org/title/Bubblewrap/Examples
	sh "$script_dir"/build.sh "$upm_file"
}

upm_add() {
	ensure_single_instance
	
	if [ "$(id -u)" = 0 ]; then
		dinit_dir=/usr/share/dinit # system services
		dbus_dir=/usr/share/dbus-1 # dbus interfaces and services
		apps_dir=/usr/share/applications
		cmd_dir=/usr/bin
		state_dir=/var/lib
		cache_dir=/var/cache
	else
		data_dir="$XDG_DATA_HOME"
		[ -z "$data_dir" ] && data_dir="$HOME"/.local/share
		dbus_dir="$data_dir"/dbus-1
		apps_dir="$data_dir"/applications

		cmd_dir="$HOME"/.local/bin
		
		state_dir="$XDG_STATE_HOME"
		[ -z "$state_dir" ] && state_dir="$HOME"/.local/state
		cache_dir="$XDG_CACHE_HOME"
		[ -z "$cache_dir" ] && cache_dir="$HOME"/.cache
	fi
	mkdir -p "$cmd_dir" "$dinit_dir" "$dbus_dir" "$apps_dir" "$state_dir" "$cache_dir"

	# if no binary is available, download source and build it
	
	# if during the installation of a package, it encounters a file that already exists, exit with error
	
	# if upm is not run as root, the executable files wil be run using helper scripts which:
	# update the package daily
	
	# for packages from unofficial sources create sandboxed executable using bubblewrap
	# https://wiki.archlinux.org/title/Bubblewrap
	# https://bxt.rs/blog/easy-sandboxing-on-linux-with-bubblewrap/
	# https://sloonz.github.io/posts/sandboxing-2/
	
	local gn_namespace=
	local pkg_name=
	
	if [ -n "$2" ]; then
		gn_namespace="$1"
		pkg_name="$2"
	else
		pkg_name="$1"
	fi
}

upm_del() {
	ensure_single_instance
	
	# if 'test "$(id -u)" = 0'
	# exit if package_name is: acpid bash bluez chrony dash dbus dte eudev fwupd gnunet systemd-boot linux netman dinit
	# 	upm tz util-linux
	# warn if package_name is sway, swapps, termulator, or uni
}

upm_update() {
	ensure_single_instance
	
	# if net is down, exit 1
	
	# before updating a package, remove its files
	
	# if interactive, and fwupd has updates available, ask user whether to update firmware
	# boot'firmware updates need special care
	# unless there is a read'only backup, firmware update is not a good idea
	# so warn and ask the user if she wants the update
	# fwupdmgr get-devices
	# fwupdmgr refresh
	# fwupdmgr get-updates
	# fwupdmgr update
}

upm_autoupdate() {
	# statusbar indicater: error, update process, update finished
	local autoupdate_done=false
	while ! autoupdate_done; do
		# do not run autoupdate when on battery or metered connection
		if [ -e /sys/class/power_supply/BAT0 ] &&
			[ "$(cat /sys/class/power_supply/BAT0/status)" = Discharging ] &&
			[ "$(cat /sys/class/power_supply/BAT0/capacity)" -lt 30 ] ||
			[ "$(nmcli --terse --field METERED general | cut -d' ' -f1)" = yes ]
		then
			sleep 5m; continue
		fi
		
		# inhibit suspend/shutdown during autoupdate
		# https://systemd.io/INHIBITOR_LOCKS/
		if elogind-inhibit --what="sleep:shutdown" --why="system update in progress" upm update; then
			autoupdate_done=true
		else
			sleep 5m
		fi
	done
}

upm_find() {
	# search for packages "$@" in trusted gnunet namespaces
	# output lines: <gnunet-namespace> <pkg-name>
}

upm_find_app() {
	# search for application packages "$@" in trusted gnunet namespaces
	# output lines: <gnunet-namespace> <pkg-name>
}

upm_list() {
	# list installed packages filterd by $1
}

upm_publish() {
	# <gnunet-namespace>/projects/
	# <gnunet-namespace>/packages/
	# <gnunet-namespace>/packages/<pkg-name>/src/
	# <gnunet-namespace>/packages/<pkg-name>/<arch>/ (arch: riscv64, aarch64, x86_64, or any)
	
	# keep two versions in repo
	
	# <pkg-name>-<version>
	
	# cross'built the package for all architectures mentioned in "$state_dir/upm.conf" (value of "arch" entry),
	# and put the results in in "~/./upm/builds/<arch>/"
	# in ".upm" scripts we can use "$carch" variable when cross'building
	# "$carch" is an empty string when not cross'building
}

case $1 in
build) upm_build "$2" ;;
add)
	if [ "$2" = - ]; then
		shift 2
		apk add "$@"
	else
		gn_namespace="$2"
		shift 2
		for pkg in "$@"; do
			upm_add "$gn_namespace" "$pkg"
		done
	fi
	;;
del)
	if []; then
		apk del "$@"
	else
		shift
		for pkg in "$@"; do
			upm_del "$pkg"
		done
	fi
	;;
update)
	apk upgrade
	upm_update
	;;
autoupdate) upm_autoupdate "$2" ;;
find)
	shift
	upm_find "$@"
	apk search "$@"
	;;
find-app)
	shift
	upm_find_app "$@"
	;;
new) . "$script_dir"/new.sh;;
new-portable) . "$script_dir"/new-portable.sh ;;
publish) upm_publish "$2" ;;
*)
	echo "usage guide:"
	echo "	upm build [<project-path>]"
	echo "	upm add [<gnunet-namespace>] <package-name>"
	echo "	upm del [<gnunet-namespace>] <package-name>"
	echo "	upm update"
	echo "	upm find"
	echo "	upm find-app"
	echo "	upm new [<device-name>] [x86_64|aarch64|riscv64]"
	echo "	upm new-portable [<device-name>] [x86_64|aarch64|riscv64]"
	echo "	upm publish"
	;;
esac
