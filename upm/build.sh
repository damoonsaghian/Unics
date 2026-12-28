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

dep() {
	# if $1 is not a gnunet namspace nor a file path: apk add $@
}

bdep() {}

# in .upm scripts after the build is done you can run tests
# [ "$(id -u)" = 0 ] || run_tests

. "$1"
