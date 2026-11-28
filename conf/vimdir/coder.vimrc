" thomp257 Vim coder vimrc.

" Load the main vimrc first.
if filereadable(expand('$HOME/.vimrc'))
  source $HOME/.vimrc
endif

" Load packages.
packadd gutentags
packloadall

" Gutentags settings.
" https://github.com/ludovicchabant/vim-gutentags
" $ ctags -f $ROOTDIR/.git/tags -R $ROOTDIR
" Turn on logging in active instance:
"   let g:gutentags_trace = 1
let g:gutentags_ctags_tagfile = ".git/tags"
set tags+=./.git/tags;,tags;


" Define and configure a start screen.
function! StartScreen()
  " Don't run if: we have commandline arguments, we don't have an empty buffer,
  " if we're not invoked as vim or gvim, or if we start in insert mode.
  if argc() ||
       \ line2byte('$') != -1 ||
       \ v:progname !~? '^[-gmnq]\=vim\=x\=\%[\.exe]$' ||
       \ &insertmode
    return
  endif

  "Create a new unnamed buffer to display our start screen
  enew

  " Set some options for this buffer to make sure that does not act like a
  " normal window.
  setlocal
    \ bufhidden=wipe
    \ buftype=nofile
    \ nobuflisted
    \ nocursorcolumn
    \ nocursorline
    \ nolist
    \ nonumber
    \ noswapfile
    \ norelativenumber

  " Write the message. Keep this inline instead of a file.
  let indent = "                   "
  call append("$","")
  call append("$","")
  call append("$", $"{indent}           VimCoder | vim IDE")
  call append("$","")
  call append("$", $"{indent} Vim is open source and freely distributable.")
  call append("$","")
  call append("$","")
  call append("$", $"{indent}     ⠀⠀⠀⠀⠀⠀⠀⢀⡠⠔⠚⠉⠩⠍⠩⠍⢩⣶⣦⣤⡀")
  call append("$", $"{indent}     ⠀⠀⠀⠀⠀⡠⡲⠑⢈⣨⠵⠊⠁⠀⠀⠀⠈⠲⢌⡻⣿⣶⣄⡀")
  call append("$", $"{indent}     ⠀⠀⠀⣠⡾⠊⠈⠉⠉⣑⣀⣀⠀⠀⠀⠀⠀⡶⢄⡈⢻⣿⠟⠻⣄")
  call append("$", $"{indent}     ⠀⠀⡐⡑⠁⢀⠏⢠⢞⠕⠚⠉⢻⣏⠀⠀⠀⠑⠀⢱⠀⠉⢇⠀⢹⣦")
  call append("$", $"{indent}     ⠀⠰⣼⠀⠀⠀⢰⡎⠁⠀⠀⠀⠀⠁⠀⠀⠀⠀⠀⠃⠀⠀⠈⠘⡟⢿⡇")
  call append("$", $"{indent}     ⠀⢷⡿⢰⠓⠀⠀⢣⠀⠀⠀⠀⠀⠀⡄⠀⠀⠀⠀⠐⠀⢄⠄⠄⢣⣸⡿")
  call append("$", $"{indent}     ⠘⣸⠁⠸⠔⢀⡀⠀⠳⠦⢤⡶⠂⠀⠀⠀⠀⠀⠀⠀⠀⡀⠣⡆⠀⣿⣷⠂")
  call append("$", $"{indent}     ⠀⣿⠀⠀⠀⠈⠁⠀⠀⠀⠀⠓⠀⠀⠀⠀⠀⠀⠀⠐⠁⠀⣀⢀⠿⢿⣿")
  call append("$", $"{indent}     ⠀⠸⡇⢀⠀⠀⡀⠀⠀⠀⠀⢄⠀⠀⠀⡄⠀⠀⠀⠀⢀⡞⢁⠄⠀⣼⡇")
  call append("$", $"{indent}     ⠀⠀⠻⡌⢆⠰⡠⠐⠈⠀⣤⠜⠒⢢⠀⠀⠀⠢⠄⢀⣈⣄⢾⢴⡿⡟")
  call append("$", $"{indent}     ⠀⠀⠀⠹⣌⡿⢄⠀⠀⠀⠣⣄⢀⠶⠃⠀⢀⣀⣀⣤⣿⢿⣶⣯⠊")
  call append("$", $"{indent}     ⠀⠀⠀⠀⠈⠛⢷⣝⡢⢔⡀⠈⠂⠤⠤⠀⢉⣹⠿⣫⣴⡿⠛⠁")
  call append("$", $"{indent}     ⠀⠀⠀⠀⠀⠀⠀⠉⠛⠲⠤⣷⣦⣶⣶⣞⣛⠛⠿⠛⠋")
  call append("$","")
  call append("$","")
  call append("$", $"{indent}                  2026")

  " When we are done writing out message set the buffer to readonly.
  setlocal
    \ nomodifiable
    \ nomodified

  " Just like with the default start page, when we switch to insert mode
  " a new buffer should be opened which we can then later save.
  nnoremap <buffer><silent> e :enew<CR>
  nnoremap <buffer><silent> i :enew <bar> startinsert<CR>
  nnoremap <buffer><silent> o :enew <bar> startinsert<CR>
endfunction

set shortmess+=I
autocmd VimEnter * call StartScreen()
