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

[ -z "$ARCH" ] && ARCH="$(uname --machine)"

# ensure single instance for each package
[ -e "$build_dir"/upm-lock ] && {
	# ask user if she wants to remove the lock, and exit if not
	exit
}
trap "trap - EXIT; rm '$build_dir'/upm-lock" EXIT INT TERM QUIT HUP PIPE
touch "$build_dir"/upm-lock

# this function can be used in .upm scripts to clone a tag branch from a git repository
gitag_clone() {
	# https://www.programming-books.io/essential/git/
	# https://man.archlinux.org/listing/git
	# https://git-scm.com/docs/partial-clone
	# --depth 1
	
	# to verify git tag signatures use ssh-keygen
	# git config --global gpg.format ssh
	# echo "$(git config --get user.email) namespaces=\"git\" $(cat "$path_to_ssh_public_key")
	# " >> "$path_to_allowed_signers_file"
	# git config --global gpg.ssh.allowedSignersFile "$path_to_allowed_signers_file"
	# 	https://blog.dbrgn.ch/2021/11/16/git-ssh-signatures/
	# 	https://www.git-tower.com/blog/setting-up-ssh-for-commit-signing/
	# 	https://calebhearth.com/sign-git-with-ssh
	# 	https://github.com/git/git/blob/master/Documentation/config/gpg.adoc
	# 	https://git-scm.com/docs/git-verify-tag
	# if a gpg key is given, download and build gpg package
}

dep() {}

bdep() {}

# a package is made of the content of a directory containg a 0.upm file
# or a <pkg-name>.upm file and all its sibling files and directories named <pkg-name> or <pkg-name>.*
# upm will search for upm files in the project directory and the first level of sub'directories

# package name: <pkg-name>/0.upm or <pkg-name>.upm
# package version: cat .data/pkg | head -n 1
# package decription: cat .data/pkg | head -n 2
# license: cat .data/license | head -n 1

# in .upm scripts after the build is done you can run tests
# [ "$(id -u)" = 0 ] || run_tests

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

. "$1"
