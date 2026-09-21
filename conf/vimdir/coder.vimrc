" thomp257 Vim coder vimrc.

" Load the main vimrc.
if filereadable(expand('$HOME/.vimrc'))
  source $HOME/.vimrc
endif

packadd gutentags
packloadall

" Gutentags
" https://github.com/ludovicchabant/vim-gutentags
" $ ctags -f $ROOTDIR/.git/tags -R $ROOTDIR
" Turn on logging in active instance:
"   let g:gutentags_trace = 1
let g:gutentags_ctags_tagfile = ".git/tags"
set tags+=./.git/tags;,tags;
