#!/usr/bin/env sh
set -e
script_dir="$(dirname "$(readlink -f "$0")")"

# upm add <pkg-name> ...: apk add <pkg-name> ...
# upm add <dir-path> <pkg-name> ...
# upm add <gnunet-namespace> <pkg-name>: if no binary is available, download source and build it

# cd <pkg-dir>

# $gnns: <pkg-dir>/../.gnunet (if empty set $gnns to <pkg-dir>)
# package name: <pkg-name>/0.upm or <pkg-name>.upm
# package version: cat .data/pkg | head -n 1
# package decription: cat .data/pkg | head -n 2
# license: cat .data/license | head -n 1

# inhibit suspend/shutdown during operations
# https://systemd.io/INHIBITOR_LOCKS/
# 
# notifications: error, update process, update finished

# atomic updates
# create a BTRFS subvolume for new /usr
# create a new sdboot entry file with new kernel and initramfs and usrflags=

# before updating a package, remove its files
# if during the installation of a package, it encounters a file that already exists, exit with error

# <gnunet-namespace>/projects/
# <gnunet-namespace>/unics-packages/
# <gnunet-namespace>/unics-packages/<pkg-name>/src/
# <gnunet-namespace>/unics-packages/<pkg-name>/<arch>/ (arch: riscv64, aarch64, x86_64, or any)

# for packages from unofficial sources create sandboxed executable using bubblewrap
# https://wiki.archlinux.org/title/Bubblewrap
# https://bxt.rs/blog/easy-sandboxing-on-linux-with-bubblewrap/
# https://sloonz.github.io/posts/sandboxing-2/

# if upm is not run as root,the executable files wil be run using helper scripts which:
# use bwrap
# update the package daily

# clang cross'compilation
# bootstraping and cross compilation
# https://www.linuxfromscratch.org/lfs/view/stable/
# https://t2sde.org/handbook/html/index.html
# https://buildroot.org/downloads/manual/manual.html
# https://github.com/glasnostlinux/glasnost
# https://github.com/iglunix
# https://github.com/oasislinux/oasis
# https://mcilloni.ovh/2021/02/09/cxx-cross-clang/
# https://libcxx.llvm.org/

# reproducible builds
# during building, a .bdep file will be created that contains all the build dependencies and their versions,
# 	in the order mentioned in the .upm file
# this file can be used to reproduce the build
# the built files then will be compared (using the CHK of files in gnunet),
# 	and if there is any incompatabilities, the user will be notified
# use gnunet-directory to get CHK of the files in official gnunet namespace
# use gnunet-publish --simulate-only to obtain the CHK of built files
# https://stagex.tools/

[ -z "$ARCH" ] && ARCH="$(uname --machine)"

# upm run as normal user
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

# ensure single instance for mutating operations
ensure_single_instance() {
	[ -e /tmp/lock.upm ] && {
		# ask user if she wants to remove the lock, and exit if not
		exit
	}
	trap "trap - EXIT; rm /tmp/lock.upm" EXIT INT TERM QUIT HUP PIPE
	touch /tmp/lock.upm
}

upm_download() {
	# download source packages into "$cache_dir"/upm/packages/src/<gnunet-namesapce>/<pkg-name>/
	# download built packages into  "$cache_dir"/upm/packages/<arch>/<gnunet-namesapce>/<pkg-name>/
	
	# if gn_namespace is revoked try the alternative ones from .data/gnunet/$gn_namespace
	# also print a warning
}

upm_build() {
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
	# if 'test "$(id -u)" = 0'
	# exit if package_name is: acpid bash bluez chrony dash dbus dte eudev fwupd gnunet systemd-boot linux netman dinit
	# 	upm tz util-linux
	# warn if package_name is sway, swapps, termulator, or uni
}

upm_update() {
	apk update
	apk upgrade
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
	# exit if system runiing time is less then 5 min
	
	[ -e /sys/class/power_supply/BAT0 ] &&
			[ "$(cat /sys/class/power_supply/BAT0/status)" = Discharging ] &&
			[ "$(cat /sys/class/power_supply/BAT0/capacity)" -lt 30 ] &&
			# watch cat /sys/class/power_supply/BAT0/status and when it's Charging, continue
		
	# if net is down, wait for it to get up
	
	# do not run autoupdate on metered connection
	metered_connection=true
	while [ $metered_connection = true ]; do
		case nmcli --terse --field METERED general in
			yes*)
				# wait for network change
				;;
			*) metered_connection = false ;;
		esac
	done
	
	elogind-inhibit --what="sleep:shutdown" --why="system update in progress" upm update
}

upm_search() {
	# search in gnunet for extra packages
}

upm_list() {
	# list installed packages filterd by $1
}

upm_publish() {
	# keep two versions in repo
	
	# <pkg-name>-<version>
	
	# cross'built the package for all architectures mentioned in "$state_dir/upm.conf" (value of "arch" entry),
	# and put the results in in "~/./upm/builds/<arch>/"
	# in ".upm" scripts we can use "$carch" variable when cross'building
	# "$carch" is an empty string when not cross'building
}

# a package is made of the content of a directory containg a 0.upm file
# or a <pkg-name>.upm file and all its sibling files and directories named <pkg-name> or <pkg-name>.*
	
# upm will search for upm files in the project directory and the first level of sub'directories

case $1 in
add) apk add $2 ;;
del) apk del $2 ;;
update)	upm_update ;;
find) apk search $2 ;;
new) . "$script_dir"/new.sh;;
newlive) ;;
*)
	echo "usage guide:"
	echo "	upm build [<project-path>]"
	echo "	upm build [<gnunet-namespace>] <package-name>"
	echo "	upm add [<gnunet-namespace>] <package-name>"
	echo "	upm del [<gnunet-namespace>] <package-name>"
	echo "	upm update"
	echo "	upm find"
	echo "	upm findapp"
	echo "	upm mkinst [<device-name>] [x86_64|aarch64|riscv64]"
	echo "	upm publish"
	;;
esac

if [ "$1" = build ]; then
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
elif [ "$1" = import ]; then
	upm_import "$2" "$3"
elif [ "$1" = install ]; then
		upm_install "$2" "$3"
elif [ "$1" = remove ]; then
	gn_namespace="$2"
	pkg_name="$3"
	pkg_dir="/upm/$gn_namespace/$pkg_name"
	
	# for packages mentioned in "imp" file:
	# , decrement the number stored in their upmcount file
	# , if the number gets zero, and it's not in $state_dir/upm/installed file, remove that package too
	
	# remove it from $state_dir/upm/installed file, but remove the package dir, only if upmcount is zero
	
	# removes the files mentioned in "$pkg_dir/exp/cmd" from "$cmd_dir"
	
	# remove corresponding symlinks in "$apps_dir" and "$dinit_dir"
	
	# remove package directory
elif [ "$1" = update ]; then
	# during update reuse unchanged files from last version
	
	# for each line in $state_dir/upm/installed
	# upm_install "$gn_namespace" "$package_name"
	
	# check in each update, if the ref count of files in .cache/upm/builds is 1, clean that package
	# file_ref_count=$(stat -c %h filename)
	
	# when the namespace directory is empty, delete it	
fi
