localhost
========================================
Shell configs and commands.

THIS IS PROVIDED "AS IS" WITHOUT ANY EXPRESSED OR IMPLIED FITNESS FOR A
PARTICULAR PURPOSE.


Dirs
----------------------------------------
- `bin/`
  - Shell commands installed by `install.sh`.
- `conf/`
  - Dot files and configs.
- `lib/`
  - Code examples and snippets.
- `opt/`
  - Misc shell commands.


Create a skeleton dir for copying
----------------------------------------
```
$ mkdir -p $HOME/tmp/skel/bin
$ ./install.sh -ak $HOME/tmp/skel

# Create tarball so it can be unpacked in place.
$ cd $HOME/tmp/skel
$ tar -f $HOME/tmp/skel.tar -C $HOME/tmp/skel -c .* *
$ cd -

$ scp $HOME/tmp/skel.tar host:/home/user/tmp/.
$ ssh user@host
# Do not clobber existing files (keep them).
$ tar -k -xf tmp/skel.tar
```
